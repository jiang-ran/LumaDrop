# LumaDrop

[中文](README.md) · [Flutter example](example/lib/main.dart)

![Default Blossom and Twilight](docs/duo.gif)

<details><summary>More palettes</summary>

![Pearl, Blossom, Ice and Lilac](docs/light.gif)

![Twilight, Aurelia and Sakura](docs/gradients.gif)

![Six night palettes rendered in Flutter](docs/palettes.png)

</details>

**LumaDropBar** is a controlled navigation bar with an elastic lens. Drag to preview a tab, release to commit, or cancel to return to the current selection. **LumaDropButton** is a standalone capsule with a touch-position highlight and spring release.

The active tab expands to reveal its label. At narrow widths the bar stacks labels below icons. Set `expand: false` to keep this stacked layout at all widths.

Wrap controls in `LumaColors(palette: LumaPalette.twilight, dayPalette: LumaPalette.blossom, child: ...)` to customize dark and light modes independently. The gallery uses a 400 px wide example, a 70 px bar and a 49 px action button. Two edge lights sweep on entry and on touch after settling. A brief ripple and glints radiate from the contact point behind the label. Reduced motion turns the effects off.

## Add to a Flutter app

Use the tagged Git dependency below. Run `flutter pub get` after editing pubspec.yaml.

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

Both controls follow theme brightness and reduced motion. Override `accent` or set `blur: 0` to skip backdrop blur. The lens simulates refraction by bending painted threads and scaling content. Give the bar bounded width, two to six matching icons and labels, and ideally 48 logical pixels per destination. Set `showThreads: false` to hide the threads or change the default 455 ms `duration`. Set `onPressed: null` to disable a button.

## Try the gallery

Widget tests run on Flutter 3.41.9. Only Flutter is required at runtime. Generate the platform runners locally with your target toolchain installed.

```sh
flutter pub get
flutter test
cd example
flutter pub get
flutter test
flutter create --platforms=android,web --no-pub .
flutter run
```

## Under the glass

The bar previews a drag locally and commits through `onChanged` on release. The lens painter bends decorative threads over a clipped backdrop blur. The button tracks the contact point for the ripple. The surrounding gradient belongs to the [example](example/lib/main.dart). The defaults are Blossom in light mode and Twilight in dark mode.

## Live studio on Windows

With Flutter, PowerShell and Python 3 installed, run `flutter pub get`, `./build-studio.ps1`, then `python studio.pyw` from the project root. Choose from five light and nine dark palettes, drag the sliders and export a Flutter snippet. The server listens on loopback only. Preferences stay in your browser.

## Contributing

Include Flutter version, viewport width, text scale and reproduction steps in bug reports. Check both reading directions and reduced motion before submitting animation changes.

[MIT license](LICENSE)
