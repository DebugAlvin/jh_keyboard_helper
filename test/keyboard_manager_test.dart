import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jh_keyboard_helper/jh_keyboard_helper.dart';

void main() {
  setUp(() {
    KeyboardManager.instance.restoreHeight(0);
    KeyboardManager.instance.updateViewInset(0);
  });
  tearDown(() {
    KeyboardManager.instance.restoreHeight(0);
    KeyboardManager.instance.updateViewInset(0);
  });

  test('updates keyboard visibility and height', () {
    final manager = KeyboardManager.instance;

    manager.updateViewInset(280);
    expect(manager.visible.value, isTrue);
    expect(manager.height.value, 280);

    manager.updateViewInset(0);
    expect(manager.visible.value, isFalse);
    expect(manager.height.value, 0);
  });

  test('normalizes invalid keyboard heights to zero', () {
    final manager = KeyboardManager.instance;

    manager.updateViewInset(-1);
    expect(manager.visible.value, isFalse);
    expect(manager.height.value, 0);

    manager.updateViewInset(double.infinity);
    expect(manager.visible.value, isFalse);
    expect(manager.height.value, 0);
  });

  test('emits height only when it changes', () async {
    final manager = KeyboardManager.instance;
    final values = <double>[];
    final subscription = manager.heightStream.listen(values.add);

    manager.updateViewInset(240);
    manager.updateViewInset(240);
    manager.updateViewInset(0);
    await Future<void>.delayed(Duration.zero);

    expect(values, [240, 0]);
    await subscription.cancel();
  });

  test('uses restored height while opening through intermediate insets', () {
    final manager = KeyboardManager.instance;
    manager.restoreHeight(280);

    manager.updateViewInset(10);
    expect(manager.viewInset.value, 10);
    expect(manager.height.value, 280);

    manager.updateViewInset(50);
    expect(manager.viewInset.value, 50);
    expect(manager.height.value, 280);
  });

  test('replaces restored height after a new height settles', () {
    final manager = KeyboardManager.instance;
    manager.restoreHeight(280);
    manager.updateViewInset(200);

    manager.settleHeight(200);

    expect(manager.settledHeight.value, 200);
    expect(manager.height.value, 200);
  });

  testWidgets('does not duplicate Scaffold keyboard avoidance', (tester) async {
    KeyboardManager.instance.updateViewInset(280);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: KeyboardPadding(child: SizedBox()),
      ),
    );

    final padding = tester.widget<AnimatedPadding>(
      find.byType(AnimatedPadding),
    );
    expect(padding.padding, EdgeInsets.zero);
  });

  testWidgets('adds keyboard inset when Scaffold avoidance is disabled', (
    tester,
  ) async {
    KeyboardManager.instance.updateViewInset(280);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: KeyboardPadding(
          scaffoldResizesForKeyboard: false,
          child: SizedBox(),
        ),
      ),
    );

    final padding = tester.widget<AnimatedPadding>(
      find.byType(AnimatedPadding),
    );
    expect(padding.padding, const EdgeInsets.only(bottom: 280));
  });

  testWidgets('barrier blocks child taps and dismisses focus', (tester) async {
    var taps = 0;
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KeyboardBarrier(
            child: Column(
              children: [
                TextField(focusNode: focusNode),
                ElevatedButton(
                  onPressed: () => taps++,
                  child: const Text('Tap'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    KeyboardManager.instance.updateViewInset(280);
    await tester.pump();
    await tester.tap(find.text('Tap'), warnIfMissed: false);
    await tester.pump();

    expect(taps, 0);
    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('dismiss widget clears focus', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KeyboardDismissOnTap(
            child: Column(
              children: [
                SizedBox(height: 60, child: TextField(focusNode: focusNode)),
                const Expanded(child: ColoredBox(color: Colors.transparent)),
              ],
            ),
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.tapAt(const Offset(390, 500));
    await tester.pump();
    expect(focusNode.hasFocus, isFalse);
  });
}
