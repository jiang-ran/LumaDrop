# LumaDrop · 流光水滴

[English](README.en.md) · [Flutter 示例](example/lib/main.dart)

![紫霞流金、香槟暮光与樱粉星云](docs/gradients.gif)

![六款深色玻璃主题](docs/palettes.png)

**LumaDropBar** 选中时展开玻璃胶囊和文字，其余标签仅显示图标。拖动时松手确认，取消手势则回到原位。宽度不足时自动改为上下排列，也可设置 `expand: false` 固定使用上下排列。

**LumaDropButton** 是可以独立使用的玻璃胶囊按钮。按下的位置决定高光中心，松手后按钮弹回原形。

0.4 版将导航栏与按钮的最小高度分别调为 70 和 49 个逻辑像素。首次出现时，两束流光沿边缘滑过。触碰时，从指尖泛起双层水纹和星芒。流光结束后停止绘制，下一次触碰会再次点亮。系统减少动画时关闭这些光效。

## 接入

在应用的 pubspec.yaml 中加入依赖，然后运行 `flutter pub get`。使用 Gitee 时把地址换成 `https://gitee.com/Jiang-Ran777/LumaDrop.git`。私有仓库需要对应平台的读取权限。

```yaml
dependencies:
  luma_drop:
    git:
      url: https://github.com/jiang-ran/LumaDrop.git
      ref: v0.5.0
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

## 调整手感

- 用 `accent` 调整高光与文字颜色。两款控件默认跟随 Flutter 亮度切换浅紫与紫霞流金。用 LumaColors(palette: LumaPalette.lagoon, child: ...) 更换深色配色。
- `blur` 默认 20，设为 0 可关闭背景模糊。透镜通过细线弯折和图文缩放模拟折射。
- 导航支持 2 至 6 项，需要有限宽度。建议每个标签至少留 48 个逻辑像素。使用短标签，图标与标签数量保持一致。
- `duration` 默认 455 毫秒，`showThreads: false` 隐藏装饰细线。控件遵循系统减少动画设置。按钮传入 `onPressed: null` 即禁用。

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
