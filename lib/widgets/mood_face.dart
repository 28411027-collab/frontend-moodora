import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const expressions = [
  ('Sad', 'Sedih', '😔', 0xffbcc9e4),
  ('Anxious', 'Cemas', '😰', 0xffe2d0ed),
  ('Calm', 'Tenang', '😌', 0xffc5dfb5),
  ('Happy', 'Bahagia', '😊', 0xffffda62),
  ('Excited', 'Bersemangat', '🤩', 0xffffb287),
  ('Loved', 'Disayang', '🥰', 0xffffc8d7),
  ('Grateful', 'Bersyukur', '🥹', 0xffffe5a6),
  ('Confident', 'Percaya diri', '😎', 0xffb4e1ed),
  ('Neutral', 'Biasa saja', '😐', 0xffe3ddcf),
  ('Tired', 'Lelah', '😴', 0xffcac4e7),
  ('Heartbroken', 'Patah hati', '😭', 0xffaebee3),
  ('Angry', 'Marah', '😠', 0xffff998b),
  ('Stressed', 'Stres', '😣', 0xffefad9c),
  ('Disappointed', 'Kecewa', '😞', 0xffe2bcc9),
  ('Lonely', 'Kesepian', '🥺', 0xffc7c1de),
  ('Confused', 'Bingung', '😕', 0xffffcc99),
];
int indexOfMood(String raw) {
  final s = raw.trim().toLowerCase();
  const aliases = {
    'senang': 3,
    'good': 3,
    'low': 0,
    'great': 4,
    'worried': 1,
    'khawatir': 1,
    'santai': 2,
    'relaxed': 2,
    'peaceful': 2,
    'stress': 12,
    'capek': 9,
    'netral': 8,
    'gembira': 3,
    'joy': 3,
    'joyful': 3,
    'bersemangat': 4,
  };
  return aliases[s] ??
      expressions.indexWhere(
        (e) => [e.$1.toLowerCase(), e.$2.toLowerCase()].contains(s),
      );
}

String moodLabel(String raw) {
  final i = indexOfMood(raw);
  return i < 0 ? raw : expressions[i].$1;
}

class MoodFace extends StatefulWidget {
  final String name, emoji;
  final double size;
  final bool animate;
  const MoodFace(
    this.name,
    this.emoji, {
    super.key,
    this.size = 54,
    this.animate = true,
  });
  @override
  State<MoodFace> createState() => _MoodFaceState();
}

class _MoodFaceState extends State<MoodFace>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3700),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(MoodFace old) {
    super.didUpdateWidget(old);
    if (old.animate != widget.animate) sync();
  }

  void sync() {
    if (widget.animate && !MediaQuery.disableAnimationsOf(context)) {
      controller.repeat();
    } else {
      controller.stop();
      controller.value = 0;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = indexOfMood(widget.name);
    if (n < 0)
      return SizedBox.square(
        dimension: widget.size,
        child: FittedBox(child: Text(widget.emoji)),
      );
    return CustomPaint(
      size: Size.square(widget.size),
      painter: FacePainter(n, controller),
    );
  }
}

class FacePainter extends CustomPainter {
  final int n;
  final Animation<double> clock;
  FacePainter(this.n, this.clock) : super(repaint: clock);
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 64);
    final p = clock.value;
    c.translate(0, math.sin(p * math.pi * 2) * 1.4);
    final pen = Paint()
      ..color = const Color(0xff302a25)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void line(double x, double y, double a, double b) =>
        c.drawLine(Offset(x, y), Offset(a, b), pen);
    void arc(double x, double y, double width, double bend) => c.drawPath(
      Path()
        ..moveTo(x - width, y)
        ..quadraticBezierTo(x, y + bend, x + width, y),
      pen,
    );
    void dot(double x, double y, double r, Color color) =>
        c.drawCircle(Offset(x, y), r, Paint()..color = color);
    dot(32, 32, 29, Color(expressions[n].$4));
    final blink = (p - .48 - n * .015).abs() < .022;
    for (final side in [-1, 1]) {
      final x = 32 + side * 10.0;
      if (n == 7) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, 29), width: 16, height: 10),
            const Radius.circular(4),
          ),
          Paint()..color = pen.color,
        );
        line(30, 28, 34, 28);
      } else if (n == 12) {
        line(x - side * 3, 29, x + side * 3, 25);
        line(x - side * 3, 29, x + side * 3, 33);
      } else if (blink) {
        line(x - 3, 29, x + 3, 29);
      } else if ([2, 4, 6, 9, 13].contains(n)) {
        arc(x, 29, 4, n == 4 ? -6 : 4);
      } else if (n == 14) {
        dot(x, 29, 4, pen.color);
        dot(x - 1, 28, 1.6, Colors.white);
      } else {
        line(x, 27, x, 30);
      }
      if ([0, 1, 11, 15].contains(n))
        line(
          x - 4,
          22,
          x + 4,
          22 + (n == 11 ? -1 : 1) * side * 3.0 + (n == 15 ? 2 : 0),
        );
      if (n == 10 || n == 6)
        dot(x, 35, n == 10 ? 3.5 : 2, const Color(0xff78b8ec));
      if (n == 5 || n == 3) dot(x + side * 5, 36, 3, const Color(0xffef9586));
    }
    if (n == 4 || n == 10) {
      c.drawOval(
        Rect.fromCenter(
          center: const Offset(32, 41),
          width: n == 4 ? 14 : 7,
          height: 9,
        ),
        Paint()..color = pen.color,
      );
    } else if (n == 1 || n == 12) {
      arc(29, 40, 3, -4);
      arc(35, 40, 3, 4);
    } else if (n == 15) {
      line(27, 41, 37, 38);
    } else if (n == 9) {
      dot(32, 40, 3, pen.color);
    } else {
      arc(
        32,
        39,
        n == 3 ? 9 : 6,
        [0, 11, 13, 14].contains(n)
            ? -7
            : n == 8
            ? 0
            : n == 2
            ? 4
            : 8,
      );
    }
  }

  @override
  bool shouldRepaint(FacePainter old) => n != old.n || clock != old.clock;
}
