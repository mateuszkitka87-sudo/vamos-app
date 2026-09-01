import 'package:flutter/material.dart';

enum CircleAnimalKind { rabbit, fox, owl, bear, cat, turtle }

/// Shared Circle avatar with optional [Hero] for person → help transitions.
class CirclePersonAvatar extends StatelessWidget {
  final String personName;
  final CircleAnimalKind animal;
  final double size;
  final bool enableHero;
  final bool softPurpleStyle;

  const CirclePersonAvatar({
    super.key,
    required this.personName,
    required this.animal,
    this.size = 48,
    this.enableHero = true,
    this.softPurpleStyle = false,
  });

  static String heroTagFor(String personName) => 'person_$personName';

  static CircleAnimalKind animalFromKey(String key) {
    switch (key) {
      case 'fox':
        return CircleAnimalKind.fox;
      case 'owl':
        return CircleAnimalKind.owl;
      case 'bear':
        return CircleAnimalKind.bear;
      case 'cat':
        return CircleAnimalKind.cat;
      case 'turtle':
        return CircleAnimalKind.turtle;
      case 'rabbit':
      default:
        return CircleAnimalKind.rabbit;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double iconSize = size * 0.54;
    final Color background =
        softPurpleStyle ? const Color(0xFFF5F0FF) : Colors.black;
    final Color stroke =
        softPurpleStyle ? const Color(0xFF8B5CF6) : Colors.white;

    final Widget avatar = Material(
      color: Colors.transparent,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: CustomPaint(
            size: Size(iconSize, iconSize),
            painter: _AnimalLinePainter(kind: animal, color: stroke),
          ),
        ),
      ),
    );

    if (!enableHero) {
      return avatar;
    }

    return Hero(
      tag: heroTagFor(personName),
      createRectTween: (begin, end) {
        return MaterialRectArcTween(begin: begin, end: end);
      },
      flightShuttleBuilder: (
        flightContext,
        animation,
        flightDirection,
        fromHeroContext,
        toHeroContext,
      ) {
        return Material(
          color: Colors.transparent,
          child: toHeroContext.widget,
        );
      },
      child: avatar,
    );
  }
}

/// Minimalist white line-art animals — same stroke style for all avatars.
class _AnimalLinePainter extends CustomPainter {
  final CircleAnimalKind kind;
  final Color color;

  const _AnimalLinePainter({
    required this.kind,
    this.color = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    switch (kind) {
      case CircleAnimalKind.rabbit:
        _paintRabbit(canvas, w, h, stroke);
      case CircleAnimalKind.fox:
        _paintFox(canvas, w, h, stroke);
      case CircleAnimalKind.owl:
        _paintOwl(canvas, w, h, stroke);
      case CircleAnimalKind.bear:
        _paintBear(canvas, w, h, stroke);
      case CircleAnimalKind.cat:
        _paintCat(canvas, w, h, stroke);
      case CircleAnimalKind.turtle:
        _paintTurtle(canvas, w, h, stroke);
    }
  }

  void _paintRabbit(Canvas canvas, double w, double h, Paint stroke) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.62),
        width: w * 0.62,
        height: h * 0.55,
      ),
      stroke,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.34, h * 0.22),
        width: w * 0.18,
        height: h * 0.42,
      ),
      stroke,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.66, h * 0.22),
        width: w * 0.18,
        height: h * 0.42,
      ),
      stroke,
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.68), 1.2, stroke);
  }

  void _paintFox(Canvas canvas, double w, double h, Paint stroke) {
    final Path face = Path()
      ..moveTo(w * 0.5, h * 0.12)
      ..lineTo(w * 0.92, h * 0.42)
      ..lineTo(w * 0.72, h * 0.88)
      ..lineTo(w * 0.28, h * 0.88)
      ..lineTo(w * 0.08, h * 0.42)
      ..close();
    canvas.drawPath(face, stroke);
    canvas.drawCircle(Offset(w * 0.38, h * 0.52), 1.4, stroke);
    canvas.drawCircle(Offset(w * 0.62, h * 0.52), 1.4, stroke);
    canvas.drawLine(
      Offset(w * 0.5, h * 0.58),
      Offset(w * 0.5, h * 0.72),
      stroke,
    );
  }

  void _paintOwl(Canvas canvas, double w, double h, Paint stroke) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.55),
        width: w * 0.78,
        height: h * 0.78,
      ),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.22, h * 0.28),
      Offset(w * 0.12, h * 0.08),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.78, h * 0.28),
      Offset(w * 0.88, h * 0.08),
      stroke,
    );
    canvas.drawCircle(Offset(w * 0.36, h * 0.5), w * 0.12, stroke);
    canvas.drawCircle(Offset(w * 0.64, h * 0.5), w * 0.12, stroke);
    final Path beak = Path()
      ..moveTo(w * 0.5, h * 0.58)
      ..lineTo(w * 0.42, h * 0.7)
      ..lineTo(w * 0.58, h * 0.7)
      ..close();
    canvas.drawPath(beak, stroke);
  }

  void _paintBear(Canvas canvas, double w, double h, Paint stroke) {
    canvas.drawCircle(Offset(w * 0.5, h * 0.58), w * 0.36, stroke);
    canvas.drawCircle(Offset(w * 0.22, h * 0.28), w * 0.14, stroke);
    canvas.drawCircle(Offset(w * 0.78, h * 0.28), w * 0.14, stroke);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.68),
        width: w * 0.28,
        height: h * 0.2,
      ),
      stroke,
    );
    canvas.drawCircle(Offset(w * 0.38, h * 0.52), 1.3, stroke);
    canvas.drawCircle(Offset(w * 0.62, h * 0.52), 1.3, stroke);
  }

  void _paintCat(Canvas canvas, double w, double h, Paint stroke) {
    canvas.drawCircle(Offset(w * 0.5, h * 0.58), w * 0.34, stroke);
    final Path leftEar = Path()
      ..moveTo(w * 0.22, h * 0.42)
      ..lineTo(w * 0.18, h * 0.1)
      ..lineTo(w * 0.4, h * 0.32)
      ..close();
    final Path rightEar = Path()
      ..moveTo(w * 0.78, h * 0.42)
      ..lineTo(w * 0.82, h * 0.1)
      ..lineTo(w * 0.6, h * 0.32)
      ..close();
    canvas.drawPath(leftEar, stroke);
    canvas.drawPath(rightEar, stroke);
    canvas.drawCircle(Offset(w * 0.38, h * 0.55), 1.3, stroke);
    canvas.drawCircle(Offset(w * 0.62, h * 0.55), 1.3, stroke);
    canvas.drawLine(
      Offset(w * 0.5, h * 0.62),
      Offset(w * 0.5, h * 0.72),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.22, h * 0.64),
      Offset(w * 0.38, h * 0.66),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.78, h * 0.64),
      Offset(w * 0.62, h * 0.66),
      stroke,
    );
  }

  void _paintTurtle(Canvas canvas, double w, double h, Paint stroke) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.55),
        width: w * 0.72,
        height: h * 0.55,
      ),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.5, h * 0.35),
      Offset(w * 0.5, h * 0.75),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.28, h * 0.48),
      Offset(w * 0.72, h * 0.48),
      stroke,
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.22), w * 0.12, stroke);
    canvas.drawLine(
      Offset(w * 0.22, h * 0.7),
      Offset(w * 0.12, h * 0.88),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.78, h * 0.7),
      Offset(w * 0.88, h * 0.88),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _AnimalLinePainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
