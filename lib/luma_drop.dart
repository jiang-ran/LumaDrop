import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Controlled glass navigation. Supply two to six short labels, matching icons
/// and a bounded width. Update [index] in [onChanged] to commit a selection.
class LumaDropBar extends StatefulWidget {
  const LumaDropBar(
      {super.key,
      required this.index,
      required this.labels,
      required this.icons,
      required this.onChanged,
      this.accent,
      this.blur = 14,
      this.duration = const Duration(milliseconds: 560),
      this.showThreads = true})
      : assert(blur >= 0 &&
            labels.length >= 2 &&
            labels.length <= 6 &&
            labels.length == icons.length &&
            index >= 0 &&
            index < labels.length);
  final int index;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onChanged;
  final Color? accent;
  final double blur;
  final Duration duration;
  final bool showThreads;
  @override
  State<LumaDropBar> createState() => _LumaDropBarState();
}

typedef _Lens = ({double position, double pull, double squash});

class _LumaDropBarState extends State<LumaDropBar> with SingleTickerProviderStateMixin {
  double? drag;
  late final clock = AnimationController(vsync: this, value: 1);
  late double target = widget.index.toDouble();
  late _Lens from = (position: target, pull: 0, squash: 0);

  _Lens at(double t) {
    if (t >= 1) return (position: target, pull: 0, squash: 0);
    final phase = math.min(1.0, t / .79);
    final eased = phase * phase * (3 - 2 * phase);
    final residual = math.pow(1 - phase, 3).toDouble();
    final bounce = math.sin(16 * (t - .67)) *
        math.exp(-math.pow((t - .79) / .16, 2)) *
        (1 - math.pow(t, 16)) *
        math.min(1.0, t * 3);
    final delta = target - from.position;
    final speed = math.pow(math.sin(math.pi * phase), 3).toDouble();
    return (
      position: from.position + delta * eased + .026 * delta.sign * bounce,
      pull: (from.pull * residual + delta.sign * speed).clamp(-1.0, 1.0),
      squash: from.squash * residual + bounce,
    );
  }

  @override
  void didUpdateWidget(LumaDropBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index && oldWidget.labels.length == widget.labels.length) return;
    drag = null;
    settle(widget.index);
  }

  void settle(int index) {
    from = at(clock.value);
    target = index.toDouble();
    clock.duration = widget.duration;
    if (widget.duration == Duration.zero || MediaQuery.disableAnimationsOf(context)) {
      clock.value = 1;
    } else {
      unawaited(clock.forward(from: 0));
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final count = widget.labels.length;
    final still = MediaQuery.disableAnimationsOf(context);
    final ink = dark ? const Color(0xffcad6ef) : const Color(0xff534b69);
    final accent = widget.accent ?? _accent(dark);
    return _Frost(
        dark: dark,
        blur: widget.blur,
        child: LayoutBuilder(builder: (context, box) {
          double position(double x) =>
              ((rtl ? box.maxWidth - x : x) * count / box.maxWidth - .5).clamp(0.0, count - 1.0);
          void track(double x) {
            final next = position(x);
            clock.stop();
            setState(() {
              drag = next;
              target = next;
              clock.value = 1;
            });
          }

          void end(bool commit) {
            final next = drag?.round();
            setState(() {
              drag = null;
              settle(widget.index);
            });
            if (commit && next != null && next != widget.index) widget.onChanged(next);
          }

          return Listener(
              onPointerCancel: (_) {
                if (drag != null) end(false);
              },
              child: GestureDetector(
                  excludeFromSemantics: true,
                  onHorizontalDragStart: (d) => track(d.localPosition.dx),
                  onHorizontalDragUpdate: (d) => track(d.localPosition.dx),
                  onHorizontalDragEnd: (_) => end(true),
                  onHorizontalDragCancel: () {
                    if (drag != null) end(false);
                  },
                  child: AnimatedBuilder(
                      animation: clock,
                      builder: (context, _) {
                        final lens = drag != null && !still
                            ? (
                                position: target,
                                pull: .30 *
                                    math.sin((target - widget.index) * math.pi).abs() *
                                    (target - widget.index).sign,
                                squash: 0.0
                              )
                            : at(still ? 1 : clock.value);
                        final physical =
                            rtl ? (position: count - 1.0 - lens.position, pull: -lens.pull, squash: lens.squash) : lens;
                        return CustomPaint(
                            painter: _Glass(physical, count, dark, accent, widget.showThreads),
                            child: Row(
                                children: List.generate(count, (i) {
                              final selected = i == widget.index;
                              final d = (i - lens.position).abs();
                              final lift = math.exp(-d * d * 6);
                              final color = Color.lerp(ink, accent, lift);
                              return Expanded(
                                  child: Semantics(
                                      selected: selected,
                                      button: true,
                                      label: widget.labels[i],
                                      onTap: () => widget.onChanged(i),
                                      excludeSemantics: true,
                                      child: InkWell(
                                          onTap: () => widget.onChanged(i),
                                          customBorder: const StadiumBorder(),
                                          child: ConstrainedBox(
                                              constraints: const BoxConstraints(minHeight: 76),
                                              child: Center(
                                                  child: Transform.scale(
                                                      scale: 1 + lift * .105,
                                                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                                                        Icon(widget.icons[i], size: 24, color: color),
                                                        const SizedBox(height: 4),
                                                        Padding(
                                                            padding: const EdgeInsets.symmetric(horizontal: 7),
                                                            child: FittedBox(
                                                                fit: BoxFit.scaleDown,
                                                                child: Text(widget.labels[i],
                                                                    maxLines: 1,
                                                                    style: TextStyle(
                                                                        height: 1.2,
                                                                        fontSize: 12,
                                                                        fontWeight: selected
                                                                            ? FontWeight.w700
                                                                            : FontWeight.w500,
                                                                        color: color)))),
                                                      ])))))));
                            })));
                      })));
        }));
  }
}

Color _accent(bool dark) => dark ? const Color(0xffacf2ff) : const Color(0xff5920a4);

class _Frost extends StatelessWidget {
  const _Frost({required this.dark, required this.blur, required this.child});
  final bool dark;
  final double blur;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(100);
    return DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: [
          BoxShadow(
              color: dark ? Colors.black26 : const Color(0x20532a86),
              blurRadius: 20,
              offset: const Offset(0, 9),
              spreadRadius: -4)
        ]),
        child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
                enabled: blur > 0,
                filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        borderRadius: radius,
                        border: Border.all(color: dark ? const Color(0x748eb3e5) : Colors.white),
                        gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: dark
                                ? const [Color(0xd22a4166), Color(0xb8152043), Color(0xc01c3751)]
                                : const [Color(0xe6ffffff), Color(0xaefaf5ff), Color(0xdfffffff)])),
                    child: Material(type: MaterialType.transparency, child: RepaintBoundary(child: child))))));
  }
}

class _Glass extends CustomPainter {
  const _Glass(this.lens, this.count, this.dark, this.accent, this.threads);
  final _Lens lens;
  final int count;
  final bool dark, threads;
  final Color accent;

  @override
  void paint(Canvas c, Size size) {
    final unit = size.width / count;
    final stretch = lens.pull.abs();
    final center = Offset((lens.position + .5) * unit, size.height / 2 - 2 * stretch);
    final rx = math.min(unit * .465, 36.0) * (1 + .68 * stretch - .10 * lens.squash);
    final ry = (size.height / 2 - 4) * (1 - .13 * stretch + .085 * lens.squash);
    final power = 2 / (2.14 + .27 * stretch);
    double signed(double v) => v.sign * math.pow(v.abs(), power).toDouble();
    Offset point(double angle) {
      final x = signed(math.cos(angle));
      final neck = 1 + .235 * lens.pull * x - .145 * stretch * math.exp(-math.pow((x + .26 * lens.pull.sign) * 4, 2));
      return center + Offset(rx * x, ry * neck * signed(math.sin(angle)));
    }

    final rim = Path()..addPolygon(List.generate(120, (i) => point(i * math.pi / 60)), true);
    final bounds = rim.getBounds();
    final stroke = Paint()..style = PaintingStyle.stroke;
    // Bend the fine background threads only inside the moving lens.
    if (threads)
      for (final gold in [false, true]) {
        final path = Path();
        for (double x = 0; x <= size.width + 2; x += 2) {
          final y = size.height * (.49 - .33 * math.sin(x / size.width * 6.2 + .4)) + (gold ? 3 : 0);
          final v = Offset(x, y) - center;
          final r2 = math.pow(v.dx / rx, 2) + math.pow(v.dy / ry, 2);
          final p = center + v * (1 + .15 * math.max(0.0, 1.0 - (r2 * r2).toDouble()));
          if (x == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        c.drawPath(
          path,
          stroke
            ..strokeWidth = (gold ? .65 : 1.1)
            ..color = gold ? const Color(0x58eabe80) : (dark ? Colors.white12 : Colors.white60),
        );
      }
    c.save();
    c.clipPath(rim, doAntiAlias: true);
    c.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0x4282dfff), Color(0x0b3594fa), Color(0x3283cdff)]
              : const [Color(0x80ffffff), Color(0x0da580d8), Color(0x70ffffff)],
          stops: const [0, .52, 1],
        ).createShader(bounds),
    );
    c.drawPath(
      rim,
      stroke
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..color = accent.withValues(alpha: dark ? .42 : .24),
    );
    c.restore();
    stroke.maskFilter = null;
    stroke.color = Colors.white;
    c.drawPath(
      rim,
      stroke
        ..strokeWidth = 1.35
        ..shader = SweepGradient(
          colors: const [
            Colors.white60,
            Color(0xffffedcc),
            Colors.white70,
            Color(0xffacecff),
            Colors.white,
            Colors.white54,
            Colors.white60
          ],
          stops: const [0, .17, .33, .46, .65, .86, 1],
        ).createShader(bounds),
    );
    stroke.shader = null;
    for (final angle in [-2.35 + .22 * lens.pull, .73]) {
      final arc = Path()
        ..addPolygon(List.generate(22, (i) => Offset.lerp(center, point(angle + i * .032), .91)!), false);
      c.drawPath(
        arc,
        stroke
          ..strokeWidth = 1.35
          ..strokeCap = StrokeCap.round
          ..color = angle < 0 ? Colors.white : Colors.white60,
      );
    }
  }

  @override
  bool shouldRepaint(_Glass oldDelegate) =>
      oldDelegate.lens != lens || oldDelegate.dark != dark || oldDelegate.count != count;
}

/// A pressable glass capsule. A null callback disables it.
class LumaDropButton extends StatefulWidget {
  const LumaDropButton(
      {super.key, required this.label, required this.onPressed, this.icon, this.accent, this.blur = 14})
      : assert(blur >= 0);
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? accent;
  final double blur;
  @override
  State<LumaDropButton> createState() => _ButtonState();
}

class _ButtonState extends State<LumaDropButton> {
  bool down = false;
  double x = .32;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.accent ?? _accent(dark);
    final enabled = widget.onPressed != null;
    return TweenAnimationBuilder<double>(
        tween: Tween(end: down && enabled ? 1.0 : 0.0),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: down ? 120 : 460),
        curve: down ? Curves.easeOutCubic : Curves.elasticOut,
        builder: (context, t, child) => Transform.scale(
            scaleX: 1 - .038 * t,
            scaleY: 1 - .105 * t,
            child: Opacity(
                opacity: enabled ? 1 : .45,
                child: _Frost(
                    dark: dark,
                    blur: widget.blur,
                    child: CustomPaint(painter: _ButtonLight(t, x, accent), child: child)))),
        child: Builder(
            builder: (ctx) => InkWell(
                onTap: widget.onPressed,
                onTapDown: enabled
                    ? (event) {
                        setState(() => x = (event.localPosition.dx / ctx.size!.width).clamp(0.0, 1.0));
                      }
                    : null,
                onHighlightChanged: (v) {
                  if (mounted) setState(() => down = v);
                },
                customBorder: const StadiumBorder(),
                child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 54),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        child:
                            Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: accent, size: 21),
                            const SizedBox(width: 9)
                          ],
                          Flexible(
                              child: Text(widget.label,
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: accent),
                                  textAlign: TextAlign.center))
                        ]))))));
  }
}

class _ButtonLight extends CustomPainter {
  const _ButtonLight(this.t, this.x, this.color);
  final double t, x;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final rect = Offset.zero & s;
    final rim = RRect.fromRectAndRadius(rect.deflate(2), Radius.circular(s.height / 2));
    c.drawRRect(
        rim,
        Paint()
          ..shader = RadialGradient(center: Alignment((x - .5) * 1.8, -.4), radius: 1.4, colors: [
            Colors.white.withValues(alpha: (.12 + .40 * t).clamp(0.0, 1.0)),
            color.withValues(alpha: .10),
            Colors.transparent
          ]).createShader(rect));
    c.drawRRect(
        rim,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..shader = const LinearGradient(
                  colors: [Colors.white70, Color(0x70b6eaff), Colors.white24, Color(0xa6ffe4ba), Colors.white70])
              .createShader(rect));
    c.drawLine(
        Offset(s.width * .21, 4),
        Offset(s.width * (.42 + .23 * t), 4),
        Paint()
          ..color = Colors.white70
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_ButtonLight old) => old.t != t || old.color != color || old.x != x;
}
