import 'package:flutter_test/flutter_test.dart';
import 'package:jh_keyboard_helper/jh_keyboard_helper.dart';
import 'package:jh_keyboard_helper_example/main.dart';

void main() {
  setUp(() {
    KeyboardManager.instance.restoreHeight(0);
    KeyboardManager.instance.updateViewInset(0);
  });

  testWidgets('shows the keyboard helper demo', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('Keyboard helper'), findsOneWidget);
    expect(find.text('Tap to show the keyboard'), findsOneWidget);
    expect(find.text('Keyboard height: 0.0'), findsOneWidget);
  });
}
