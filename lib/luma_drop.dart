import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Palettes use a base, two pools of light and two rim colors.
enum LumaPalette {
  amethyst(0x100d21, 0x553490, 0x30205a, 0xdcbaff, 0xffdb9f),
  lagoon(0x041820, 0x00546b, 0x13736d, 0x78fbdb, 0x9adaff),
  champagne(0x141211, 0x493425, 0x796044, 0xffdb94, 0xfff4de),
  rose(0x24101e, 0x873d57, 0x532847, 0xffadc2, 0xffdbb7),
  glacier(0x0b1628, 0x234779, 0x376990, 0x8cd9ff, 0xdceaff),
  graphite(0x0e1015, 0x343840, 0x525869, 0xc1cadb, 0xffffff),
  twilight(0x160e29, 0x6939b3, 0xb95288, 0xc699ff, 0xffda92, 0xff89bf),
  aurelia(0x211124, 0x472080, 0xc1823f, 0xffcc71, 0xffadcc, 0xc59aff),
  sakura(0x240d2a, 0xba467e, 0x5934ab, 0xff94be, 0xd8b4ff, 0xffdb99),
  daylight(0xece7ff, 0xbf98fd, 0xffd6c5, 0xacecff, 0xffedcc, 0x5920a4),
  pearl(0xfffbf4, 0xedd098, 0xffeed4, 0xd7ab58, 0xffdf92, 0x80500e),
  blossom(0xffedf6, 0xfda4c4, 0xffd9ca, 0xff77aa, 0xffc09e, 0x9d245a),
  ice(0xecfaff, 0x8fc7ff, 0x92f2f4, 0x62acff, 0x55e4ee, 0x075993),
  lilac(0xf3eaff, 0xb796ff, 0xffdb9d, 0xb477ff, 0xffbd56, 0x6924ac);

  bool get customDay => this == pearl || this == blossom || this == ice || this == lilac;

  const LumaPalette(this._base, this._left, this._right, this._a, this._b, [this._mid]);
  final int? _mid;
  Color? get middle => _mid == null ? null : Color(0xff000000 | _mid);
  final int _base, _left, _right, _a, _b;
  Color get base => Color(0xff000000 | _base);
  Color get left => Color(0xff000000 | _left);
  Color get right => Color(0xff000000 | _right);
  Color get shine => Color(0xff000000 | _a);
  Color get edge => Color(0xff000000 | _b);
}

/// Applies light and dark palettes to all descendant LumaDrop controls.
class LumaColors extends InheritedWidget {
  const LumaColors({super.key, required this.palette, this.dayPalette = LumaPalette.blossom, required super.child});
  final LumaPalette palette, dayPalette;
  static LumaPalette of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LumaColors>();
    return Theme.of(context).brightness == Brightness.light
        ? scope?.dayPalette ?? LumaPalette.blossom
        : scope?.palette ?? LumaPalette.twilight;
  }

  @override
  bool updateShouldNotify(LumaColors oldWidget) => oldWidget.palette != palette || oldWidget.dayPalette != dayPalette;
}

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
      this.blur = 20,
      this.height = 70,
      this.iconSize = 25,
      this.fontSize = 13,
      this.lensWidth = 20,
      this.duration = const Duration(milliseconds: 455),
      this.expand = true,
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
  final double height, iconSize, fontSize, lensWidth;
  final Duration duration;
  final bool expand;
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
    final palette = LumaColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final count = widget.labels.length;
    final still = MediaQuery.disableAnimationsOf(context);
    final ink = dark
        ? const Color(0xffe2e7ff)
        : palette.customDay
            ? Color.lerp(palette.middle, const Color(0xff534b69), .65)!
            : const Color(0xff534b69);
    final accent = widget.accent ?? _accent(dark, palette);
    return _Frost(
        dark: dark,
        blur: widget.blur,
        child: LayoutBuilder(builder: (context, box) {
          final extra = widget.expand && box.maxWidth >= count * 48 + 48
              ? math.min(widget.lensWidth, math.min(box.maxWidth * .30, box.maxWidth - count * 48))
              : 0.0;
          final unit = (box.maxWidth - extra) / count;
          double position(double x) =>
              (((rtl ? box.maxWidth - x : x) - extra * .5) / unit - .5).clamp(0.0, count - 1.0);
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
                            painter: _Glass(physical, count, dark, accent, widget.showThreads, extra, palette),
                            child: Row(
                                children: List.generate(count, (i) {
                              final selected = i == widget.index;
                              final d = (i - lens.position).abs();
                              final lift = math.exp(-d * d * 6);
                              final color = Color.lerp(ink, accent, lift);
                              final share = (1 - (i - lens.position.clamp(0.0, count - 1.0)).abs()).clamp(0.0, 1.0);
                              return Expanded(
                                  flex: ((unit + extra * share) * 100).round().clamp(1, 1000000),
                                  child: Semantics(
                                      selected: selected,
                                      button: true,
                                      label: widget.labels[i],
                                      onTap: () => widget.onChanged(i),
                                      excludeSemantics: true,
                                      child: InkWell(
                                          splashFactory: NoSplash.splashFactory,
                                          highlightColor: Colors.transparent,
                                          onTap: () => widget.onChanged(i),
                                          customBorder: const StadiumBorder(),
                                          child: ConstrainedBox(
                                              constraints: BoxConstraints(minHeight: widget.height),
                                              child: Center(
                                                  child: Transform.scale(
                                                      scale: 1 + lift * .105,
                                                      child: extra > 0
                                                          ? Padding(
                                                              padding: const EdgeInsets.symmetric(horizontal: 12),
                                                              child: FittedBox(
                                                                  fit: BoxFit.scaleDown,
                                                                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                                                                    Icon(widget.icons[i],
                                                                        size: widget.iconSize, color: color),
                                                                    ClipRect(
                                                                        child: Align(
                                                                            alignment: AlignmentDirectional.centerStart,
                                                                            widthFactor: share,
                                                                            child: Opacity(
                                                                                opacity: ((share - .68) / .32)
                                                                                    .clamp(0.0, 1.0),
                                                                                child: Padding(
                                                                                    padding: const EdgeInsetsDirectional
                                                                                        .only(start: 8),
                                                                                    child: Text(widget.labels[i],
                                                                                        maxLines: 1,
                                                                                        style: TextStyle(
                                                                                            fontSize: widget.fontSize,
                                                                                            fontWeight: FontWeight.w600,
                                                                                            letterSpacing: -.25,
                                                                                            color: color)))))),
                                                                  ])))
                                                          : Column(mainAxisSize: MainAxisSize.min, children: [
                                                              Icon(widget.icons[i],
                                                                  size: widget.iconSize, color: color),
                                                              const SizedBox(height: 4),
                                                              Padding(
                                                                  padding: const EdgeInsets.symmetric(horizontal: 7),
                                                                  child: FittedBox(
                                                                      fit: BoxFit.scaleDown,
                                                                      child: Text(widget.labels[i],
                                                                          maxLines: 1,
                                                                          style: TextStyle(
                                                                              height: 1.2,
                                                                              fontSize: widget.fontSize - 1,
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

Color _accent(bool dark, LumaPalette palette) =>
    dark ? Color.lerp(palette.shine, Colors.white, .48)! : palette.middle ?? const Color(0xff5920a4);

class _Frost extends StatelessWidget {
  const _Frost({this.enabled = true, required this.dark, required this.blur, required this.child});
  final bool enabled;
  final bool dark;
  final double blur;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final palette = LumaColors.of(context);
    final radius = BorderRadius.circular(100);
    return DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: [
          BoxShadow(
              color: dark
                  ? Colors.black26
                  : palette.customDay
                      ? palette.middle!.withValues(alpha: .13)
                      : const Color(0x20532a86),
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
                        border: Border.all(color: dark ? palette.shine.withValues(alpha: .38) : Colors.white),
                        gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: dark
                                ? [
                                    Color.lerp(palette.base, palette.left, .42)!.withValues(alpha: .7),
                                    Color.lerp(palette.base, palette.middle ?? palette.base, .115)!
                                        .withValues(alpha: .73),
                                    Color.lerp(palette.base, palette.right, .42)!.withValues(alpha: .7)
                                  ]
                                : palette.customDay
                                    ? [Colors.white70, palette.base.withValues(alpha: .46), Colors.white70]
                                    : const [Color(0x94ffffff), Color(0x6efaf5ff), Color(0xafFFFFFF)])),
                    child: Material(
                        type: MaterialType.transparency,
                        child: _Gleam(dark: dark, enabled: enabled, child: RepaintBoundary(child: child)))))));
  }
}

class _Glass extends CustomPainter {
  const _Glass(this.lens, this.count, this.dark, this.accent, this.threads, this.extra, this.palette);
  final LumaPalette palette;
  final double extra;
  final _Lens lens;
  final int count;
  final bool dark, threads;
  final Color accent;

  @override
  void paint(Canvas c, Size size) {
    final unit = (size.width - extra) / count;
    final stretch = lens.pull.abs();
    final center = Offset((lens.position + .5) * unit + extra * .5, size.height / 2 - 2 * stretch);
    final rx = (extra > 0 ? (unit + extra) * .5 - 7 : math.min(unit * .465, 36.0)) *
        (1 + (extra > 0 ? .23 : .68) * stretch - .06 * lens.squash);
    final ry = (size.height / 2 - 4.5) * (1 - .13 * stretch + .085 * lens.squash);
    final power = 2 / (2.14 + (extra > 0 ? 1.23 * (1 - stretch) : 0) + .27 * stretch);
    double signed(double v) => v.sign * math.pow(v.abs(), power).toDouble();
    Offset point(double angle) {
      final x = signed(math.cos(angle));
      final neck = 1 + .235 * lens.pull * x - .145 * stretch * math.exp(-math.pow((x + .26 * lens.pull.sign) * 4, 2));
      return center + Offset(rx * x, ry * neck * signed(math.sin(angle)));
    }

    final rim = Path()..addPolygon(List.generate(120, (i) => point(i * math.pi / 60)), true);
    final bounds = rim.getBounds();
    c.save();
    c.clipPath(Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), rim));
    c.drawPath(
        rim.shift(const Offset(0, 3)),
        Paint()
          ..color = dark
              ? Colors.black38
              : palette.customDay
                  ? palette.middle!.withValues(alpha: .32)
                  : const Color(0x60543680)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    c.restore();
    final stroke = Paint()..style = PaintingStyle.stroke;
    // Bend the fine background threads only inside the moving lens.
    if (threads)
      for (final gold in [false, true]) {
        final path = Path();
        for (double x = 0; x <= size.width + 2; x += 2) {
          final y = size.height * (.77 - .065 * math.sin(x / size.width * 6.2 + .4)) + (gold ? 3 : 0);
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
            ..color = gold
                ? (dark
                    ? palette.edge.withValues(alpha: .44)
                    : palette.customDay
                        ? palette.edge.withValues(alpha: .55)
                        : const Color(0x44eabe80))
                : (dark ? Colors.white12 : Colors.white60),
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
              ? [
                  palette.shine.withValues(alpha: .36),
                  palette.middle?.withValues(alpha: .14) ?? palette.base.withValues(alpha: .08),
                  palette.edge.withValues(alpha: .21)
                ]
              : palette.customDay
                  ? [Colors.white, palette.shine.withValues(alpha: .16), Colors.white60]
                  : const [Color(0xceffffff), Color(0x0da580d8), Color(0x70ffffff)],
          stops: const [0, .52, 1],
        ).createShader(bounds),
    );
    c.drawPath(
      rim,
      stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..color = accent.withValues(alpha: dark ? .26 : .24),
    );
    c.restore();
    stroke.maskFilter = null;
    stroke.color = Colors.white;
    c.drawPath(
      rim,
      stroke
        ..strokeWidth = 1.35
        ..shader = SweepGradient(
          colors: [
            Colors.white60,
            palette.edge,
            dark ? palette.middle ?? Colors.white70 : Colors.white70,
            palette.shine,
            Colors.white,
            Colors.white54,
            Colors.white60
          ],
          stops: const [0, .17, .33, .46, .65, .86, 1],
        ).createShader(bounds),
    );
    stroke.shader = null;
    for (final angle in [-2.78 + .17 * lens.pull, .36]) {
      final arc = Path();
      for (int i = 0; i <= 42; i++) {
        final a = angle + i * .026;
        final w = math.sin(i * math.pi / 42);
        final p = Offset.lerp(center, point(a), .91)!;
        if (i == 0) {
          arc.moveTo(p.dx, p.dy);
        } else {
          arc.lineTo(p.dx, p.dy);
        }
        if (i > 0)
          c.drawLine(
              Offset.lerp(center, point(a - .026), .91)!,
              p,
              Paint()
                ..strokeWidth = .25 + 1.95 * w
                ..strokeCap = StrokeCap.round
                ..color = Colors.white.withValues(alpha: w * .90));
      }
      c.drawPath(
          arc,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2)
            ..color = Colors.white54);
    }
    if (stretch > .01) {
      final a = -math.pi / 2 + lens.pull * 1.25;
      final glint = point(a);
      c.drawCircle(
          glint,
          6,
          Paint()
            ..color = Colors.white.withValues(alpha: .85 * stretch)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      c.drawCircle(glint, 1.8, Paint()..color = Colors.white.withValues(alpha: stretch));
    }
    final flare = point(-2.55 + .17 * lens.pull);
    c.drawCircle(Offset.lerp(center, flare, .78)!, 1.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Glass oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.threads != threads ||
      oldDelegate.palette != palette ||
      oldDelegate.extra != extra ||
      oldDelegate.lens != lens ||
      oldDelegate.dark != dark ||
      oldDelegate.count != count;
}

/// A pressable glass capsule. A null callback disables it.
class LumaDropButton extends StatefulWidget {
  const LumaDropButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon,
      this.accent,
      this.blur = 20,
      this.height = 49,
      this.iconSize = 17,
      this.fontSize = 16,
      this.horizontalPadding = 22})
      : assert(blur >= 0);
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height, iconSize, fontSize, horizontalPadding;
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
    final palette = LumaColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = widget.accent ?? _accent(dark, palette);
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
                    enabled: enabled,
                    child: CustomPaint(painter: _ButtonLight(t, x, accent, dark, palette), child: child)))),
        child: Builder(
            builder: (ctx) => InkWell(
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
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
                    constraints: BoxConstraints(minHeight: widget.height),
                    child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding, vertical: 6),
                        child:
                            Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, color: accent, size: widget.iconSize),
                            const SizedBox(width: 9)
                          ],
                          Flexible(
                              child: Text(widget.label,
                                  style:
                                      TextStyle(fontWeight: FontWeight.w600, fontSize: widget.fontSize, color: accent),
                                  textAlign: TextAlign.center))
                        ]))))));
  }
}

class _ButtonLight extends CustomPainter {
  const _ButtonLight(this.t, this.x, this.color, this.dark, this.palette);
  final LumaPalette palette;
  final bool dark;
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
          ..shader = LinearGradient(colors: [
            dark ? palette.middle ?? Colors.white70 : Colors.white70,
            dark
                ? palette.shine
                : palette.customDay
                    ? palette.shine.withValues(alpha: .65)
                    : const Color(0x70b6eaff),
            Colors.white24,
            dark
                ? palette.edge
                : palette.customDay
                    ? palette.edge.withValues(alpha: .82)
                    : const Color(0xa6ffe4ba),
            Colors.white70
          ]).createShader(rect));
    c.save();
    c.clipRRect(rim);
    final focus = Offset(x * s.width, s.height * .55);
    c.drawCircle(
        focus,
        math.max(0.0, 8 + t * 36),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white.withValues(alpha: t.clamp(0.0, 1.0) * .85)
          ..strokeWidth = 2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    for (final bottom in [false, true]) {
      final y = bottom ? s.height - 4 : 4.0;
      final band = Rect.fromLTWH(6, y - 2, s.width - 12, 4);
      c.drawLine(
          Offset(6, y),
          Offset(s.width - 6, y),
          Paint()
            ..strokeWidth = 1.5
            ..shader = LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: const [Color(0x00ffffff), Colors.white, Color(0x00ffffff)],
                stops: [0, (bottom ? .7 : .25) + t * .18, 1]).createShader(band));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_ButtonLight old) =>
      old.palette != palette || old.dark != dark || old.t != t || old.color != color || old.x != x;
}

class _Gleam extends StatefulWidget {
  const _Gleam({required this.dark, required this.enabled, required this.child});
  final bool dark, enabled;
  final Widget child;
  @override
  State<_Gleam> createState() => _GleamState();
}

class _GleamState extends State<_Gleam> with TickerProviderStateMixin {
  late final AnimationController sweep, pulse;
  @override
  void initState() {
    super.initState();
    sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 2060));
    pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 640), value: 1);
  }

  Offset touch = Offset.zero;
  bool active = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(_Gleam old) {
    super.didUpdateWidget(old);
    sync();
  }

  void sync() {
    final next = widget.enabled && !MediaQuery.disableAnimationsOf(context);
    if (next == active) return;
    active = next;
    if (active) {
      unawaited(sweep.forward(from: 0));
    } else {
      sweep.stop();
      pulse.stop();
    }
  }

  @override
  void dispose() {
    sweep.dispose();
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) {
        if (!active) return;
        touch = e.localPosition;
        unawaited(pulse.forward(from: 0));
        if (!sweep.isAnimating) unawaited(sweep.forward(from: 0));
      },
      child: CustomPaint(
          painter: active ? _LightPass(sweep, pulse, () => touch, widget.dark, LumaColors.of(context)) : null,
          child: widget.child));
}

class _LightPass extends CustomPainter {
  _LightPass(this.sweep, this.pulse, this.touch, this.dark, this.palette)
      : super(repaint: Listenable.merge([sweep, pulse]));
  final Animation<double> sweep, pulse;
  final LumaPalette palette;
  final Offset Function() touch;
  final bool dark;
  @override
  void paint(Canvas c, Size size) {
    final cold = dark
        ? palette.edge
        : palette.customDay
            ? palette.shine
            : const Color(0xffaa74ff);
    final warm = dark
        ? palette.shine
        : palette.customDay
            ? palette.edge
            : const Color(0xffffdd96);
    final u = sweep.value;
    if (u > 0 && u < 1) {
      final box = (Offset.zero & size).deflate(1.6);
      final contour =
          (Path()..addRRect(RRect.fromRectAndRadius(box, Radius.circular(size.height / 2)))).computeMetrics().first;
      final length = contour.length;
      final intensity = math.sin(math.pi * u);
      for (final offset in [0.0, .5]) {
        final head = ((u + offset) % 1) * length;
        final tint = dark && palette.middle != null
            ? Color.lerp(offset == 0 ? cold : warm, palette.middle, math.sin(math.pi * u))!
            : offset == 0
                ? cold
                : warm;
        for (var j = 0; j < 16; j++) {
          final f = 1 - j / 16;
          final start = (head - (j + 1) * length * .009) % length;
          final piece = contour.extractPath(start, math.min(length, start + length * .0095));
          c.drawPath(
              piece,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeCap = StrokeCap.round
                ..strokeWidth = 1.95 * f + .25
                ..color = Color.lerp(tint, Colors.white, math.pow(f, 4).toDouble())!.withValues(alpha: f * intensity));
        }
        final p = contour.getTangentForOffset(head)!.position;
        c.drawCircle(
            p,
            6,
            Paint()
              ..color = tint.withValues(alpha: intensity * .95)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        c.drawCircle(p, 1.8, Paint()..color = Colors.white.withValues(alpha: intensity));
      }
    }
    final t = pulse.value;
    if (t >= 1) return;
    final center = touch();
    final r = Curves.easeOutCubic.transform(t) * size.height * .82;
    final fade = (1 - t) * (1 - t);
    c.drawCircle(center, r, Paint()..color = cold.withValues(alpha: .23 * fade));
    for (final lag in [0.0, .17]) {
      if (t <= lag) continue;
      c.drawCircle(
          center,
          r * (1 - lag * 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6 * (1 - t) + .3
            ..color = (lag == 0 ? Colors.white : cold).withValues(alpha: (1 - t) * .78));
    }
    for (int i = 0; i < 9; i++) {
      final a = i * math.pi * 2 / 9 + .38;
      final at = center + Offset.fromDirection(a, r * (.6 + .11 * (i % 4)));
      final h = (i.isEven ? 4.5 : 2.8) * math.sin(math.pi * math.sqrt(t));
      final pen = Paint()
        ..strokeWidth = 1.35
        ..strokeCap = StrokeCap.round
        ..color = (i % 3 == 0 ? warm : Colors.white).withValues(alpha: 1 - t);
      c.drawLine(at - Offset(0, h), at + Offset(0, h), pen);
      c.drawLine(at - Offset(h * .72, 0), at + Offset(h * .72, 0), pen);
    }
  }

  @override
  bool shouldRepaint(_LightPass oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.palette != palette || oldDelegate.sweep != sweep;
}
