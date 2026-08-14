# jh_keyboard_helper

[English](https://github.com/DebugAlvin/jh_keyboard_helper/blob/main/README.md) | 简体中文

面向 Flutter 应用的键盘可见状态、收起操作、交互遮罩和布局辅助组件。

## 功能

- 无需平台插件即可监听键盘是否显示及其高度。
- 点击指定区域时收起当前焦点。
- 键盘显示期间拦截底层页面交互。
- 仅在 `Scaffold` 未自动避让键盘时添加底部间距。
- 在应用边界集中维护明确、可控的键盘行为。

## 安装

```yaml
dependencies:
  jh_keyboard_helper: ^0.1.0
```

## 快速开始

在应用根部附近安装 `KeyboardBuilder`：

```dart
import 'package:flutter/material.dart';
import 'package:jh_keyboard_helper/jh_keyboard_helper.dart';

Future<void> main() async {
  final cachedHeight = await loadKeyboardHeight();
  runApp(
    KeyboardBuilder(
      initialHeight: cachedHeight,
      onHeightSettled: saveKeyboardHeight,
      child: const MyApp(),
    ),
  );
}
```

页面按需使用对应组件：

```dart
KeyboardDismissOnTap(
  child: Scaffold(
    body: const TextField(),
  ),
)
```

## 完整 Flutter 示例工程

[`example`](example/) 目录是一个可以直接运行的完整 Flutter 应用，并非只有
`main.dart` 的代码片段。工程包含 Android、iOS、Web、macOS、Linux 和 Windows
平台 Runner。

```bash
cd example
fvm flutter pub get
fvm flutter run
```

示例工程展示：

- 在应用根部安装 `KeyboardBuilder`；
- 点击输入框外部收起焦点；
- 使用 `KeyboardBarrier` 保证收起键盘的同一次点击不会触发底层内容；
- 监听 `KeyboardManager` 提供的键盘高度。

## 受控交互遮罩

`KeyboardBarrier` 会在键盘显示期间有意拦截所有点击。第一次点击可以收起键盘，但不会同时触发遮罩下方的控件，适合需要避免误提交或误跳转的页面。

```dart
KeyboardBarrier(
  dismissOnTap: true,
  child: checkoutContent,
)
```

如果键盘只能由明确操作收起，可将 `dismissOnTap` 设为 `false`；此时遮罩仍会阻止底层交互。

## 键盘布局间距

`KeyboardPadding` 默认假设外层 `Scaffold` 使用
`resizeToAvoidBottomInset: true`，因此不会重复添加键盘高度。

关闭 Scaffold 自动避让时，需要同步配置：

```dart
Scaffold(
  resizeToAvoidBottomInset: false,
  body: KeyboardPadding(
    scaffoldResizesForKeyboard: false,
    child: content,
  ),
)
```

## 监听键盘状态

`KeyboardManager.instance.visible` 和 `height` 提供 `ValueListenable`，
`heightStream` 可供基于 Stream 的调用方使用。高度单位为逻辑像素。

键盘展开动画期间，Flutter 会连续回调多个中间 inset，例如
`10 → 20 → 50 → 最终高度`。`KeyboardBuilder` 会等待指标稳定后再调用
`onHeightSettled`。应用可以持久化该高度，并在下次启动时通过 `initialHeight`
恢复；恢复后的高度可以避免布局跟随动画中间值反复跳动。持久化仍由应用层负责，本包
不会绑定 `shared_preferences` 等具体存储方案。

## API 概览

| API | 职责 |
| --- | --- |
| `KeyboardBuilder` | 在应用边界监听 Flutter 窗口指标 |
| `KeyboardManager` | 暴露共享的键盘显示状态和高度 |
| `KeyboardDismissOnTap` | 点击其区域时收起焦点 |
| `KeyboardBarrier` | 键盘显示期间拦截内容交互 |
| `KeyboardPadding` | 按需添加带动画的底部间距 |

## 能力边界

本包不渲染自定义键盘、不负责表单校验，也不会修改平台窗口模式。运行时仅依赖 Flutter。

## License

使用 MIT License，详见 [LICENSE](LICENSE)。
