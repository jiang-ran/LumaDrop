import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_drop/luma_drop.dart';
import 'package:luma_drop_example/main.dart';

void main() {
  testWidgets('switch gallery themes', (tester) async {
    await tester.pumpWidget(const Gallery());
    await tester.tap(find.text('Twilight'));
    await tester.pumpAndSettle();
    expect(find.text('Blossom'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();
    expect(tester.widget<LumaDropBar>(find.byType(LumaDropBar)).index, 2);
  });
  const path = String.fromEnvironment('FRAMES');
  if (path.isEmpty) return;
  testWidgets('render the live controls', (tester) async {
    final key = GlobalKey();
    final index = ValueNotifier(0);
    await tester.runAsync(() async {
      for (final item in {
        'MaterialIcons': const String.fromEnvironment('ICON_FONT'),
        'Demo': const String.fromEnvironment('TEXT_FONT')
      }.entries) {
        final loader = FontLoader(item.key)
          ..addFont(Future.value(ByteData.sublistView(File(item.value).readAsBytesSync())));
        await loader.load();
      }
    });
    Widget stage(bool night, String title, [LumaPalette? day]) => Theme(
        data: ThemeData(fontFamily: 'Demo', brightness: night ? Brightness.dark : Brightness.light),
        child: Material(
            child: Backdrop(
                night: night,
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 26),
                    child: Column(children: [
                      Row(children: [
                        Icon(Icons.water_drop_outlined,
                            color: night ? const Color(0xfff5f7ff) : (day ?? LumaPalette.blossom).middle, size: 29),
                        const SizedBox(width: 7),
                        Text('LumaDrop',
                            style: TextStyle(
                                fontSize: 28,
                                letterSpacing: -1.15,
                                fontWeight: FontWeight.bold,
                                color: night ? Colors.white : const Color(0xff322451))),
                        const Spacer(),
                        LumaDropButton(
                            icon: night ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                            label: title,
                            onPressed: () {}),
                      ]),
                      const SizedBox(height: 22),
                      ValueListenableBuilder<int>(
                          valueListenable: index,
                          builder: (context, i, _) =>
                              LumaDropBar(index: i, labels: labels, icons: icons, onChanged: (n) => index.value = n)),
                    ])))));
    await tester.binding.setSurfaceSize(const Size(928, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Widget card(int i) => SizedBox(
        width: 464,
        child: LumaColors(
            palette: LumaPalette.values[i],
            child: stage(
                true,
                const [
                  'Amethyst',
                  'Lagoon',
                  'Champagne',
                  'Rose',
                  'Glacier',
                  'Graphite',
                  'Twilight',
                  'Aurelia',
                  'Sakura'
                ][i])));
    const light = bool.fromEnvironment('LIGHT');
    Widget swatch(LumaPalette p, String title) => SizedBox(
        width: 464, child: LumaColors(palette: LumaPalette.twilight, dayPalette: p, child: stage(false, title, p)));
    await tester.binding.setSurfaceSize(light ? const Size(928, 460) : const Size(464, 650));
    await tester.pumpWidget(MaterialApp(
        home: Center(
            child: RepaintBoundary(
                key: key,
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: light
                        ? [
                            Row(children: [swatch(LumaPalette.pearl, 'Pearl'), swatch(LumaPalette.blossom, 'Blossom')]),
                            Row(children: [swatch(LumaPalette.ice, 'Ice'), swatch(LumaPalette.lilac, 'Lilac')])
                          ]
                        : const bool.fromEnvironment('DUO')
                            ? [
                                SizedBox(width: 464, child: stage(false, 'Blossom')),
                                SizedBox(width: 464, child: stage(true, 'Twilight'))
                              ]
                            : [card(6), card(7), card(8)])))));
    await tester.pumpAndSettle();
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    int number = 0;
    for (final tab in [0, 1, 2, 3, 0]) {
      index.value = tab;
      await tester.pump();
      for (int i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() async {
          final img = await boundary.toImage(pixelRatio: 1.5);
          final data = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$path/${number++}.png').writeAsBytesSync(data!.buffer.asUint8List());
          img.dispose();
        });
      }
    }
  });
}
