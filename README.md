# LumaDrop · 流光水滴

Flutter 玻璃导航栏和胶囊按钮。手指拖动时，水滴沿着标签滑行，松手才切换页面。按钮的涟漪从实际落指处扩散。

[English](README.en.md) · [示例](example/lib/main.dart) · [实现原理](#实现原理) · [调节器](#实时调节器) · [MIT](LICENSE)

![樱粉水晶和紫霞流金的实际 Flutter 动效](docs/duo.gif)

| 运行环境 | 依赖 | 主题 | 交互 |
| --- | --- | --- | --- |
| Flutter 3.27+ · Dart 3.6+ | 运行时仅 Flutter | 5 浅色 · 9 深色 | 点击、拖动、回弹、减少动画 |

## 快速接入

将依赖加入应用的 `pubspec.yaml`，执行 `flutter pub get`。控件的选中状态由应用持有，可以直接使用现有页面索引。

```yaml
dependencies:
  luma_drop:
    git:
      url: https://github.com/jiang-ran/LumaDrop.git
      ref: v0.6.0
```

```dart
import 'package:flutter/material.dart';
import 'package:luma_drop/luma_drop.dart';

class Controls extends StatefulWidget {
  const Controls({super.key});

  @override
  State<Controls> createState() => _ControlsState();
}

class _ControlsState extends State<Controls> {
  int page = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LumaDropBar(
        index: page,
        labels: const ['Home', 'Explore', 'Saved'],
        icons: const [Icons.home, Icons.explore, Icons.favorite_border],
        onChanged: (value) => setState(() => page = value),
      ),
      const SizedBox(height: 24),
      LumaDropButton(
        icon: Icons.arrow_forward,
        label: 'Next',
        onPressed: () => setState(() => page = (page + 1) % 3),
      ),
    ],
  );
}
```

## 实现原理

在 [lib/luma_drop.dart](lib/luma_drop.dart) 中可以沿着一次点击阅读代码。

1. **定位** — `LumaDropBar` 根据可用宽度、标签和文字缩放决定布局。空间足够时展开当前标签，紧凑布局让文字位于图标下方。拖动只预览位置，取消后回到原选项。
2. **形变** — `_Lens` 记录位置、拉伸与压缩。动画控制器推进形变，`_Glass` 绘制玻璃边界、阴影和受透镜影响的细线。折射是绘制模拟，背景模糊由 `BackdropFilter` 提供。
3. **反馈** — `_Gleam` 和 `_LightPass` 在入场和触摸时绘制边缘流光、水纹与星芒。系统开启减少动画时停用这组特效。
4. **主题** — `LumaColors` 读取 Flutter 亮度。背景由宿主应用提供，示例的丝绸渐变在 [Backdrop](example/lib/main.dart) 中，控件本身不会覆盖页面。

## 调整手感

| 参数 | 导航栏 | 按钮 |
| --- | --- | --- |
| `height` | 70 | 49 |
| `iconSize` / `fontSize` | 25 / 13 | 17 / 16 |
| `lensWidth` | 选中项增宽 20 | — |
| `horizontalPadding` | — | 22 |
| `blur` | 20 | 20 |


- 用 `accent` 调整高光与文字颜色。两款控件默认跟随 Flutter 亮度切换樱粉水晶与紫霞流金。用 `LumaColors(palette: LumaPalette.twilight, dayPalette: LumaPalette.blossom, child: ...)` 分别设置深浅配色。调节器会在本机浏览器中分别记住两个选择。
- `blur` 默认 20，设为 0 可关闭背景模糊。透镜通过细线弯折和图文缩放模拟折射。
- 导航支持 2 至 6 项，需要有限宽度。建议每个标签至少留 48 个逻辑像素。使用短标签，图标与标签数量保持一致。
- `duration` 默认 455 毫秒，`showThreads: false` 隐藏装饰细线。控件遵循系统减少动画设置。按钮传入 `onPressed: null` 即禁用。

## 实时调节器

Windows 上准备 Flutter、PowerShell 和 Python 3，在仓库根目录执行以下命令。首次构建后可双击「打开调节器.cmd」。修改源码后请重新构建。

```powershell
flutter pub get
./build-studio.ps1
python studio.pyw
```

在浏览器中选择浅色或深色，拖动滑块，点击预览里的目标或拖动水滴。用「复制代码」带走两套配色和尺寸。调节器只监听本机 127.0.0.1，偏好保存在浏览器中。

<details>
<summary>查看全部配色和动效</summary>

白金流光、樱粉水晶、冰蓝琉璃、浅紫鎏金。另保留原版紫晶微光（daylight）。

![浅色](docs/light.gif)

![深色渐变](docs/gradients.gif)

![深色单色系](docs/palettes.png)

</details>

## 运行示例

使用 Flutter 3.41.9 完成组件测试。运行时只依赖 Flutter。示例按需生成平台工程，运行前准备好目标平台工具链。

```sh
flutter pub get
flutter test
cd example
flutter pub get
flutter test
flutter create --platforms=android,web --no-pub .
flutter run
```

## 参与开发

提交交互问题时，请附 Flutter 版本、屏幕宽度、文字缩放和复现步骤。修改动效时请同时检查快速反向切换、从右到左布局和减少动画。欢迎提交 Issue 或 PR。

使用 [MIT 许可证](LICENSE)。复制或分发代码时请保留版权与许可声明。
