import 'dart:async';

import 'package:flutter/widgets.dart';

import 'keyboard_manager.dart';

/// Observes Flutter window metrics and updates [KeyboardManager].
class KeyboardBuilder extends StatefulWidget {
  const KeyboardBuilder({
    super.key,
    required this.child,
    this.initialHeight = 0,
    this.settleDuration = const Duration(milliseconds: 300),
    this.onHeightSettled,
  });

  /// The application subtree that uses the shared keyboard state.
  final Widget child;

  /// A keyboard height restored from application storage.
  final double initialHeight;

  /// How long metrics must remain unchanged before the height is settled.
  final Duration settleDuration;

  /// Called once an opening animation reaches a stable non-zero height.
  final ValueChanged<double>? onHeightSettled;

  @override
  State<KeyboardBuilder> createState() => _KeyboardBuilderState();
}

class _KeyboardBuilderState extends State<KeyboardBuilder>
    with WidgetsBindingObserver {
  Timer? _settleTimer;

  @override
  void initState() {
    super.initState();
    KeyboardManager.instance.restoreHeight(widget.initialHeight);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateKeyboard());
  }

  @override
  void didUpdateWidget(covariant KeyboardBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialHeight != widget.initialHeight) {
      KeyboardManager.instance.restoreHeight(widget.initialHeight);
    }
  }

  @override
  void dispose() {
    _settleTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _updateKeyboard();

  void _updateKeyboard() {
    if (!mounted) return;
    final view = View.maybeOf(context);
    if (view == null) return;

    final inset = view.viewInsets.bottom / view.devicePixelRatio;
    KeyboardManager.instance.updateViewInset(inset);
    _settleTimer?.cancel();
    if (inset <= 0) return;

    _settleTimer = Timer(widget.settleDuration, () {
      KeyboardManager.instance.settleHeight(inset);
      widget.onHeightSettled?.call(inset);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
