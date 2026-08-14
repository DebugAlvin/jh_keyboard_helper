import 'package:flutter/material.dart';

import 'keyboard_manager.dart';

/// Places a full-size interaction barrier over [child] while the keyboard is
/// visible.
///
/// The barrier intentionally intercepts all pointer taps. This makes keyboard
/// dismissal explicit and prevents an underlying action from running in the
/// same tap that closes the keyboard.
class KeyboardBarrier extends StatelessWidget {
  const KeyboardBarrier({
    super.key,
    required this.child,
    this.dismissOnTap = true,
    this.barrierColor,
  });

  final Widget child;

  /// Whether tapping the barrier dismisses the current focus.
  ///
  /// When false, the barrier still blocks interaction with [child].
  final bool dismissOnTap;

  /// The overlay color. Defaults to transparent.
  final Color? barrierColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        ValueListenableBuilder<bool>(
          valueListenable: KeyboardManager.instance.visible,
          builder: (context, visible, _) {
            if (!visible) return const SizedBox.shrink();
            return Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: dismissOnTap
                    ? () => FocusManager.instance.primaryFocus?.unfocus()
                    : null,
                child: ColoredBox(color: barrierColor ?? Colors.transparent),
              ),
            );
          },
        ),
      ],
    );
  }
}
