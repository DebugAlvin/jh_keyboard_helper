import 'dart:async';

import 'package:flutter/foundation.dart';

/// Shares the live keyboard state and the last settled keyboard height.
class KeyboardManager {
  KeyboardManager._();

  /// The process-wide keyboard state manager.
  static final KeyboardManager instance = KeyboardManager._();

  final ValueNotifier<bool> _visible = ValueNotifier(false);
  final ValueNotifier<double> _viewInset = ValueNotifier(0);
  final ValueNotifier<double> _height = ValueNotifier(0);
  final ValueNotifier<double> _settledHeight = ValueNotifier(0);
  final StreamController<double> _heightStream = StreamController.broadcast();

  /// Whether the software keyboard currently occupies vertical space.
  ValueListenable<bool> get visible => _visible;

  /// The latest live bottom inset reported by Flutter, in logical pixels.
  ValueListenable<double> get viewInset => _viewInset;

  /// The effective layout height while the keyboard is visible.
  ///
  /// A restored settled height is preferred during the opening animation so
  /// intermediate insets do not make the layout jump repeatedly.
  ValueListenable<double> get height => _height;

  /// The last restored or settled keyboard height.
  ValueListenable<double> get settledHeight => _settledHeight;

  /// Emits whenever the effective [height] changes.
  Stream<double> get heightStream => _heightStream.stream;

  /// Restores a persisted keyboard height before the keyboard first opens.
  void restoreHeight(double height) {
    final normalizedHeight = _normalize(height);
    _settledHeight.value = normalizedHeight;
    if (_visible.value) _setEffectiveHeight(normalizedHeight);
  }

  /// Records a live bottom inset reported by Flutter window metrics.
  void updateViewInset(double inset) {
    final normalizedInset = _normalize(inset);
    _viewInset.value = normalizedInset;
    _visible.value = normalizedInset > 0;

    if (normalizedInset == 0) {
      _setEffectiveHeight(0);
      return;
    }

    final restoredHeight = _settledHeight.value;
    _setEffectiveHeight(
      restoredHeight > normalizedInset ? restoredHeight : normalizedInset,
    );
  }

  /// Marks [height] as the final value after the keyboard animation settles.
  void settleHeight(double height) {
    final normalizedHeight = _normalize(height);
    if (normalizedHeight == 0) return;
    _settledHeight.value = normalizedHeight;
    if (_visible.value) _setEffectiveHeight(normalizedHeight);
  }

  double _normalize(double value) => value.isFinite && value > 0 ? value : 0;

  void _setEffectiveHeight(double value) {
    if (_height.value == value) return;
    _height.value = value;
    _heightStream.add(value);
  }
}
