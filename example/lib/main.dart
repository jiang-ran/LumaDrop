import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:luma_drop/luma_drop.dart';

void main() => runApp(const Gallery());

class Gallery extends StatefulWidget {
  const Gallery({super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  bool night = false;
  int index = 0;
  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: night ? Brightness.dark : Brightness.light),
      home: Scaffold(
          body: Backdrop(
              night: night,
              child: SafeArea(
                  child: Center(
                      child: SingleChildScrollView(
                          padding: const EdgeInsets.all(18),
                          child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 400),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.water_drop_outlined,
                                    size: 50, color: night ? const Color(0xfff5f7ff) : LumaPalette.blossom.middle),
                                const SizedBox(height: 16),
                                const Text('LumaDrop',
                                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.w700, letterSpacing: -2.6)),
                                const SizedBox(height: 12),
                                const Text('Drag the lens or tap a destination.'),
                                const SizedBox(height: 40),
                                LumaDropBar(
                                    index: index,
                                    labels: labels,
                                    icons: icons,
                                    onChanged: (i) => setState(() => index = i)),
                                const SizedBox(height: 36),
                                LumaDropButton(
                                    label: night ? 'Blossom' : 'Twilight',
                                    icon: night ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                                    onPressed: () => setState(() => night = !night))
                              ]))))))));
}

const labels = ['Home', 'Explore', 'Saved', 'Profile'];
const icons = [Icons.home_rounded, Icons.explore_outlined, Icons.favorite_border_rounded, Icons.person_outline_rounded];

class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.night, required this.child});
  final bool night;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      ClipRect(child: CustomPaint(painter: _Silk(night, LumaColors.of(context)), child: child));
}

class _Silk extends CustomPainter {
  const _Silk(this.night, this.palette);
  final LumaPalette palette;
  final bool night;
  @override
  void paint(Canvas c, Size s) {
    final rect = Offset.zero & s;
    c.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: night
                      ? [palette.base, Color.lerp(palette.base, palette.left, .18)!, palette.base]
                      : palette.customDay
                          ? [palette.base, Colors.white, Color.lerp(palette.base, palette.left, .58)!]
                          : const [Color(0xffece7ff), Color(0xfffff6f0), Color(0xffc7c2fa)])
              .createShader(rect));
    for (final (x, y, color) in [(0.12, .69, palette.left.toARGB32()), (.88, .25, palette.right.toARGB32())]) {
      c.drawCircle(
          Offset(s.width * x, s.height * y),
          s.longestSide * .61,
          Paint()
            ..shader = RadialGradient(colors: [Color(color), Color(color).withValues(alpha: 0)])
                .createShader(Rect.fromCircle(center: Offset(s.width * x, s.height * y), radius: s.longestSide * .6)));
    }
    if (night && palette.middle != null) {
      final glow = palette == LumaPalette.twilight ? palette.edge : palette.middle!;
      final center = Offset(s.width * (palette == LumaPalette.sakura ? .18 : .77),
          s.height * (palette == LumaPalette.twilight ? .94 : .08));
      final radius = s.longestSide * .46;
      c.drawCircle(
          center,
          radius,
          Paint()
            ..shader = RadialGradient(colors: [glow.withValues(alpha: .58), glow.withValues(alpha: 0)])
                .createShader(Rect.fromCircle(center: center, radius: radius)));
    }
    for (int i = 0; i < 28; i++) {
      final path = Path();
      for (int j = 0; j <= 120; j++) {
        final u = j / 120;
        final y = s.height * (.52 + .19 * math.sin(u * 5.1 + i * .023) + .006 * i);
        if (j == 0) {
          path.moveTo(0, y);
        } else {
          path.lineTo(u * s.width, y);
        }
      }
      c.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = i == 0 ? 1.3 : .6
            ..color = i == 0
                ? (night || palette.customDay ? palette.edge.withValues(alpha: .6) : const Color(0x9ffbe2ab))
                : Colors.white.withValues(alpha: (28 - i) * .009));
    }
  }

  @override
  bool shouldRepaint(_Silk oldDelegate) => night != oldDelegate.night || palette != oldDelegate.palette;
}
