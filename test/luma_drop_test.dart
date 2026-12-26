import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_drop/luma_drop.dart';

void main() {
  testWidgets('default and custom palettes follow brightness', (tester) async {
    for (final mode in Brightness.values) {
      final light = mode == Brightness.light;
      for (final custom in [false, true]) {
        final probe = Builder(builder: (context) {
          expect(
              LumaColors.of(context),
              custom
                  ? (light ? LumaPalette.ice : LumaPalette.lagoon)
                  : (light ? LumaPalette.blossom : LumaPalette.twilight));
          return const SizedBox();
        });
        await tester.pumpWidget(Theme(
            data: ThemeData(brightness: mode),
            child:
                custom ? LumaColors(palette: LumaPalette.lagoon, dayPalette: LumaPalette.ice, child: probe) : probe));
      }
    }
  });
  testWidgets('studio defaults match the 400 px reference layout', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
          width: 400,
          child: LumaDropBar(
            index: 0,
            labels: const ['Home', 'Explore', 'Saved', 'Profile'],
            icons: const [Icons.home, Icons.explore, Icons.star, Icons.person],
            onChanged: (_) {},
          )),
      const SizedBox(height: 36),
      LumaDropButton(label: 'Save', icon: Icons.favorite_outline_rounded, onPressed: () {}),
    ]))));
    final bar = find.byType(LumaDropBar);
    final button = find.byType(LumaDropButton);
    final nav = tester.widget<LumaDropBar>(bar);
    final action = tester.widget<LumaDropButton>(button);
    expect(tester.getSize(bar), const Size(400, 70));
    expect(tester.getSize(button).height, 49);
    expect(tester.getTopLeft(button).dy - tester.getBottomLeft(bar).dy, 36);
    expect([nav.lensWidth, nav.iconSize, nav.fontSize, nav.blur, nav.duration.inMilliseconds], [20, 25, 13, 20, 455]);
    expect(nav.showThreads, isTrue);
    expect([action.horizontalPadding, action.iconSize, action.fontSize, action.blur], [22, 17, 16, 20]);
    await tester.pumpAndSettle();
  });
  testWidgets('selected tab expands only with enough room and opt-in style', (tester) async {
    for (final (width, expand) in [(400.0, true), (220.0, true), (400.0, false)]) {
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: SizedBox(
            width: width,
            child: LumaDropBar(
              index: 1,
              expand: expand,
              labels: const ['Home', 'Explore', 'Saved', 'Profile'],
              icons: const [Icons.home, Icons.explore, Icons.star, Icons.person],
              onChanged: (_) {},
            ),
          ),
        ),
      ));
      final controls = find.byType(InkWell);
      final first = tester.getSize(controls.at(0)).width;
      final active = tester.getSize(controls.at(1)).width;
      expect(active > first + 1, expand && width == 400);
      expect(first, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    }
  });
  for (final rtl in [true, false]) {
    for (final still in [true, false]) {
      testWidgets('tap, reverse, release and cancel • rtl=$rtl reduced=$still', (tester) async {
        var selected = 0;
        final events = <int>[];
        await tester.pumpWidget(MaterialApp(
            home: MediaQuery(
                data: MediaQueryData(disableAnimations: still, textScaler: const TextScaler.linear(1.6)),
                child: Directionality(
                    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                    child: Center(
                        child: SizedBox(
                            width: 312,
                            child: StatefulBuilder(
                                builder: (context, setState) => LumaDropBar(
                                      index: selected,
                                      labels: const ['Home', 'Explore', 'Saved', 'Profile'],
                                      icons: const [Icons.home, Icons.explore, Icons.star, Icons.person],
                                      onChanged: (v) => setState(() {
                                        selected = v;
                                        events.add(v);
                                      }),
                                    ))))))));
        Finder tab(int i) => find.byType(InkWell).at(i);
        for (final i in [3, 1, 0]) {
          await tester.tap(tab(i));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 85));
        }
        expect(events, [3, 1, 0]);
        final drag = await tester.startGesture(tester.getCenter(tab(0)));
        await drag.moveTo(tester.getCenter(tab(1)));
        await tester.pump();
        await drag.moveTo(tester.getCenter(tab(3)));
        await tester.pump();
        expect(selected, 0);
        await drag.up();
        await tester.pumpAndSettle();
        expect(events, [3, 1, 0, 3]);
        final canceled = await tester.startGesture(tester.getCenter(tab(3)));
        await canceled.moveTo(tester.getCenter(tab(0)));
        await tester.pump();
        await canceled.cancel();
        await tester.pumpAndSettle();
        expect(events, [3, 1, 0, 3]);
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('capsule executes once and respects disabled state', (tester) async {
    var calls = 0;
    for (final enabled in [true, false]) {
      await tester.pumpWidget(MaterialApp(
          home: Center(
              child: LumaDropButton(label: 'Save', icon: Icons.star, onPressed: enabled ? () => calls++ : null))));
      final touch = await tester.startGesture(tester.getCenter(find.text('Save')));
      await tester.pump(const Duration(milliseconds: 180));
      await tester.pump(const Duration(milliseconds: 150));
      await touch.up();
      await tester.pumpAndSettle();
      expect(calls, 1);
    }
  });
}
