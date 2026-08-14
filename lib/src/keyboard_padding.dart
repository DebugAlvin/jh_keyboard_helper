import 'package:flutter/material.dart';

import 'keyboard_manager.dart';

/// Adds keyboard-aware bottom padding when the surrounding [Scaffold] does not
/// resize its body automatically.
class KeyboardPadding extends StatelessWidget {
  const KeyboardPadding({
    super.key,
    required this.child,
    this.scaffoldResizesForKeyboard = true,
    this.animated = true,
    this.duration = const Duration(milliseconds: 250),
    this.curve = Curves.easeOut,
  });

  final Widget child;

  /// Mirrors the surrounding [Scaffold.resizeToAvoidBottomInset] setting.
  ///
  /// The default avoids adding the keyboard height twice. Set this to false
  /// when the surrounding scaffold also uses
  /// `resizeToAvoidBottomInset: false`.
  final bool scaffoldResizesForKeyboard;
  final bool animated;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: KeyboardManager.instance.height,
      builder: (context, height, _) {
        final keyboardInset = scaffoldResizesForKeyboard ? 0.0 : height;
        final padding = EdgeInsets.only(bottom: keyboardInset);
        if (!animated) return Padding(padding: padding, child: child);
        return AnimatedPadding(
          duration: duration,
          curve: curve,
          padding: padding,
          child: child,
        );
      },
    );
  }
}
