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
    await tester.tap(find.text('Red + Blue'));
    await tester.pumpAndSettle();
    expect(find.text('Daylight'), findsOneWidget);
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
    Widget stage(bool night) => Theme(
        data: ThemeData(fontFamily: 'Demo', brightness: night ? Brightness.dark : Brightness.light),
        child: Material(
            child: Backdrop(
                night: night,
                child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 26),
                    child: Column(children: [
                      Row(children: [
                        Icon(Icons.water_drop_outlined,
                            color: night ? const Color(0xfff5f7ff) : const Color(0xff7134b9), size: 29),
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
                            label: night ? 'Red + Blue' : 'Daylight',
                            onPressed: () {}),
                      ]),
                      const SizedBox(height: 22),
                      ValueListenableBuilder<int>(
                          valueListenable: index,
                          builder: (context, i, _) =>
                              LumaDropBar(index: i, labels: labels, icons: icons, onChanged: (n) => index.value = n)),
                    ])))));
    await tester.pumpWidget(MaterialApp(
        home: Center(
            child: RepaintBoundary(
                key: key,
                child: SizedBox(
                    width: 464,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [stage(false), stage(true)]))))));
    await tester.pumpAndSettle();
    var frame = 0;
    for (final i in [0, 1, 2, 3, 1, 0]) {
      if (i != index.value) {
        final targets = find.byIcon(icons[i]);
        final points = [tester.getCenter(targets.first), tester.getCenter(targets.last)];
        for (final p in points) {
          await tester.tapAt(p);
        }
      }
      await tester.pump();
      TestGesture? press;
      for (int k = 0; k < 26; k++) {
        if (k == 5 && (i == 0 || i == 3))
          press = await tester.startGesture(tester.getCenter(find.text(i == 0 ? 'Daylight' : 'Red + Blue')));
        if (k == 14) await press?.up();
        await tester.pump(const Duration(milliseconds: 40));
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.6);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$path/${frame++}.png').writeAsBytesSync(data!.buffer.asUint8List());
          image.dispose();
        });
      }
    }
  });
}
