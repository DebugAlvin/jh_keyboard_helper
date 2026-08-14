# jh_keyboard_helper example

A complete Flutter application demonstrating `KeyboardBuilder`,
`KeyboardDismissOnTap`, `KeyboardBarrier`, `KeyboardPadding`, and keyboard state
observation.

The project includes Android, iOS, web, macOS, Linux, and Windows runners and
can be opened directly in Android Studio, IntelliJ IDEA, or VS Code.

Run it from this directory:

```bash
fvm flutter pub get
fvm flutter run
```

Tap the text field to show the software keyboard. While it is visible, the
barrier consumes the first background tap and dismisses focus without
triggering the underlying content.

During the opening animation, Flutter may report several intermediate keyboard
insets before reaching the final height. The example stores the settled height
with `shared_preferences` and restores it through `KeyboardBuilder.initialHeight`
on the next launch.
