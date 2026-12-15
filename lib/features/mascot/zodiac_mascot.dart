import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/localization.dart';
import 'mood.dart';
import 'zodiac_theme.dart';

class ZodiacMascot extends StatefulWidget {
  const ZodiacMascot({
    super.key,
    required this.zodiac,
    this.mood = MascotMood.calmGood,
    this.size = 88,
    this.animated = false,
    this.avatar = false,
    this.thanks = false,
  });

  final ZodiacTheme zodiac;
  final MascotMood mood;
  final double size;
  final bool animated;
  final bool avatar;
  final bool thanks;

  @override
  State<ZodiacMascot> createState() => _ZodiacMascotState();
}

class _ZodiacMascotState extends State<ZodiacMascot>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(vsync: this);
  bool _reduceMotion = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _updateMotion();
  }

  @override
  void didUpdateWidget(covariant ZodiacMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zodiac != widget.zodiac ||
        oldWidget.mood != widget.mood ||
        oldWidget.animated != widget.animated) {
      _updateMotion();
    }
  }

  void _updateMotion() {
    _motion.stop();
    _motion.value = 0;
    if (_reduceMotion || !widget.animated) return;
    final period = widget.zodiac.motionPeriod;
    _motion.duration = Duration(
      milliseconds: switch (widget.mood) {
        MascotMood.sickDirtyMonthly => period + 1100,
        MascotMood.panicDaily => 340 + period ~/ 9,
        MascotMood.happyWelcome => period,
        MascotMood.calmGood => period + 1700,
      },
    );
    _motion.repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final zodiac = widget.zodiac;
    final mood = widget.mood;
    final path = switch (widget) {
      ZodiacMascot(avatar: true) when zodiac.id == ZodiacId.dog =>
        'assets/icon/header_corgi.png',
      ZodiacMascot(thanks: true) when zodiac.id == ZodiacId.dog =>
        'assets/mascot/corgi_thanks.png',
      _ => zodiac.imagePath(mood),
    };
    Widget art = Image.asset(
      path,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      cacheWidth: widget.size <= 48 ? 96 : 320,
      errorBuilder: (_, _, _) => ZodiacVectorMascot(zodiac: zodiac, mood: mood),
    );
    if (widget.avatar) art = ClipOval(child: art);
    return Semantics(
      image: true,
      label: '${zodiac.name(context.l10n)} · ${moodLabel(context.l10n, mood)}',
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _motion,
            child: art,
            builder: (context, child) {
              final phase = _motion.value * math.pi * 2;
              final wave = math.sin(phase);
              final movement = .65 + zodiac.id.index * .045;
              final (x, y, angle, scale) = switch (mood) {
                MascotMood.sickDirtyMonthly => (0.0, 0.0, wave * .055, 1.0),
                MascotMood.panicDaily => (wave * 4, 0.0, wave * .02, 1.0),
                MascotMood.happyWelcome => (
                  0.0,
                  -wave.abs() * 6,
                  wave * .025,
                  1.0,
                ),
                MascotMood.calmGood => (0.0, 0.0, wave * .025, 1 + wave * .02),
              };
              final (animalX, animalY, animalAngle) = switch (zodiac.id) {
                ZodiacId.rat => (math.sin(phase * 2) * 1.6, 0.0, 0.0),
                ZodiacId.ox => (0.0, 0.0, wave * .045),
                ZodiacId.tiger => (wave * 1.4, -wave.abs(), 0.0),
                ZodiacId.cat => (0.0, 0.0, math.sin(phase * 2) * .028),
                ZodiacId.dragon => (0.0, -wave.abs() * 4, wave * .027),
                ZodiacId.snake => (wave * 3, 0.0, -wave * .045),
                ZodiacId.horse => (0.0, -math.sin(phase * 2).abs() * 2.6, 0.0),
                ZodiacId.goat => (0.0, -wave.abs() * 2.4, -wave * .033),
                ZodiacId.monkey => (wave * 1.8, -wave.abs(), wave * .04),
                ZodiacId.rooster => (0.0, -math.sin(phase * 3).abs() * 2, 0.0),
                ZodiacId.dog => (0.0, 0.0, wave * .035),
                ZodiacId.pig => (wave * 1.3, wave * 1.3, 0.0),
              };
              return Transform.translate(
                offset: Offset(x * movement + animalX, y * movement + animalY),
                child: Transform.rotate(
                  angle: angle * movement + animalAngle,
                  child: Transform.scale(scale: scale, child: child),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class ZodiacVectorMascot extends StatelessWidget {
  const ZodiacVectorMascot({
    super.key,
    required this.zodiac,
    required this.mood,
  });
  final ZodiacTheme zodiac;
  final MascotMood mood;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ZodiacPainter(zodiac, mood),
    child: const SizedBox.expand(),
  );
}

class _ZodiacPainter extends CustomPainter {
  const _ZodiacPainter(this.zodiac, this.mood);
  final ZodiacTheme zodiac;
  final MascotMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final scale = size.shortestSide / 100;
    canvas.translate(
      (size.width - 100 * scale) / 2,
      (size.height - 100 * scale) / 2,
    );
    canvas.scale(scale);
    final coat = zodiac.coat;
    const stroke = Color(0xff5a3b33);
    const warm = Color(0xffffe7ca);
    const pink = Color(0xffdb8a8b);
    final fill = Paint()..isAntiAlias = true;
    final outline = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void oval(
      double x,
      double y,
      double w,
      double h,
      Color color, {
      bool edged = true,
    }) {
      final rect = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
      canvas.drawOval(rect, fill..color = color);
      if (edged) canvas.drawOval(rect, outline);
    }

    void shape(Color color, List<Offset> points) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, fill..color = color);
      canvas.drawPath(path, outline);
    }

    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), outline);

    void arc(
      double x,
      double y,
      double w,
      double h,
      double start,
      double sweep,
    ) => canvas.drawArc(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      start,
      sweep,
      false,
      outline,
    );

    final id = zodiac.id;
    final snake = id == ZodiacId.snake;
    final bird = id == ZodiacId.rooster;
    final horned = [ZodiacId.ox, ZodiacId.goat, ZodiacId.dragon].contains(id);
    final rounded = [
      ZodiacId.rat,
      ZodiacId.tiger,
      ZodiacId.monkey,
    ].contains(id);

    oval(50, 88, 66, 10, zodiac.tint, edged: false);
    if (snake) {
      oval(56, 77, 59, 19, coat);
      arc(59, 75, 42, 9, 0, math.pi);
    } else {
      if (id == ZodiacId.monkey || id == ZodiacId.rat || id == ZodiacId.pig) {
        arc(76, 69, 32, 23, -.8 * math.pi, 1.5 * math.pi);
      }
      if (id == ZodiacId.dragon || bird) {
        shape(coat, const [
          Offset(62, 74),
          Offset(88, 58),
          Offset(84, 76),
          Offset(71, 81),
        ]);
        shape(coat, const [
          Offset(38, 74),
          Offset(12, 58),
          Offset(16, 76),
          Offset(29, 81),
        ]);
      }
      oval(50, 71, 49, 34, coat);
      oval(50, 72, 25, 22, warm, edged: false);
      oval(34, 83, 17, 10, coat);
      oval(66, 83, 17, 10, coat);
    }

    if (id == ZodiacId.horse) oval(54, 32, 47, 24, stroke);
    if (bird) {
      for (final (x, y) in [(43.0, 27.0), (51.0, 23.0), (59.0, 27.0)]) {
        oval(x, y, 10, 15, pink);
      }
    } else if (!snake) {
      for (final (x, side) in [(29.0, -1.0), (71.0, 1.0)]) {
        if (rounded || horned) {
          oval(x, 36, 19, 17, coat);
          oval(x, 36, 11, 9, pink, edged: false);
        } else {
          shape(coat, [
            Offset(x - 9, 43),
            Offset(x + side * 7, 21),
            Offset(x + 11, 39),
          ]);
          shape(pink, [
            Offset(x - 4, 39),
            Offset(x + side * 5, 29),
            Offset(x + 6, 38),
          ]);
        }
        if (horned) {
          shape(warm, [
            Offset(x, 36),
            Offset(x + side * 11, 21),
            Offset(x - side * 5, 27),
          ]);
        }
      }
    }

    oval(50, 51, snake ? 54 : 59, 45, coat);
    if (id == ZodiacId.monkey || id == ZodiacId.horse || id == ZodiacId.goat) {
      oval(50, 58, 41, 28, warm, edged: false);
    }
    if (id == ZodiacId.tiger) {
      for (final (x, y) in [(50.0, 30.0), (38.0, 33.0), (62.0, 33.0)]) {
        shape(stroke, [Offset(x - 2, y), Offset(x + 2, y), Offset(x, y + 7)]);
      }
    }
    if (id == ZodiacId.cat || id == ZodiacId.rat || id == ZodiacId.tiger) {
      line(30, 56, 19, 53);
      line(30, 59, 20, 62);
      line(70, 56, 81, 53);
      line(70, 59, 80, 62);
    }
    for (final x in [35.0, 65.0]) {
      oval(x, 56, 9, 5, pink, edged: false);
    }

    // Glasses match the Stitch illustrations.
    oval(39, 47, 17, 15, coat.withValues(alpha: .04));
    oval(61, 47, 17, 15, coat.withValues(alpha: .04));
    line(47, 47, 53, 47);
    for (final x in [39.0, 61.0]) {
      switch (mood) {
        case MascotMood.sickDirtyMonthly:
          line(x - 3, 45, x + 3, 49);
          line(x - 3, 49, x + 3, 45);
        case MascotMood.panicDaily:
          oval(x, 47, 7, 9, Colors.white);
          oval(x, 47, 2.7, 4, stroke, edged: false);
        case MascotMood.happyWelcome:
          arc(x, 49, 8, 7, math.pi, math.pi);
        case MascotMood.calmGood:
          oval(x, 47, 4, 5, stroke, edged: false);
      }
    }
    if (bird || id == ZodiacId.dragon) {
      shape(warm, const [Offset(45, 54), Offset(55, 54), Offset(50, 59)]);
    } else if (id == ZodiacId.pig || id == ZodiacId.ox) {
      oval(50, 55, 15, 8, pink);
      oval(47, 55, 2, 3, stroke, edged: false);
      oval(53, 55, 2, 3, stroke, edged: false);
    } else {
      oval(50, 54, 6, 4, stroke, edged: false);
    }
    switch (mood) {
      case MascotMood.sickDirtyMonthly:
        arc(50, 66, 9, 5, math.pi, math.pi);
        oval(29, 65, 7, 4, const Color(0xffa16b48), edged: false);
        oval(59, 74, 8, 4, const Color(0xffa16b48), edged: false);
      case MascotMood.panicDaily:
        oval(50, 64, 7, 8, stroke);
        shape(const Color(0xffa4cbe0), const [
          Offset(79, 39),
          Offset(76, 49),
          Offset(83, 47),
        ]);
      case MascotMood.happyWelcome:
        oval(50, 63, 12, 7, stroke);
        oval(50, 65, 7, 3, pink, edged: false);
        shape(const Color(0xffe8ba62), const [
          Offset(86, 26),
          Offset(88, 31),
          Offset(93, 33),
          Offset(88, 35),
          Offset(86, 40),
          Offset(84, 35),
          Offset(79, 33),
          Offset(84, 31),
        ]);
      case MascotMood.calmGood:
        arc(50, 61, 10, 6, 0, math.pi);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZodiacPainter oldDelegate) =>
      oldDelegate.zodiac != zodiac || oldDelegate.mood != mood;
}
