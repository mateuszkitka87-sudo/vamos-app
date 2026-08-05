import 'package:flutter/material.dart';
import 'package:vamos_app/theme/app_colors.dart';
import 'package:vamos_app/theme/app_radius.dart';
import 'package:vamos_app/theme/app_shadows.dart';
import 'package:vamos_app/theme/app_spacing.dart';
import 'package:vamos_app/theme/app_text_styles.dart';

/// UI-only person picker for the Circle module.
///
/// Hardcoded demo data — no backend, add, edit, or delete.
class CircleSelectPersonScreen extends StatelessWidget {
  const CircleSelectPersonScreen({super.key});

  static const double _backButtonSize = 46;

  static const List<_DemoPerson> _people = <_DemoPerson>[
    _DemoPerson(
      animal: _AnimalKind.rabbit,
      name: 'Babcia Zosia',
      latestTask: 'Pomoc z zakupami',
      dateLabel: 'Dzisiaj • 10:30',
    ),
    _DemoPerson(
      animal: _AnimalKind.fox,
      name: 'Tata',
      latestTask: 'Transport do lekarza',
      dateLabel: 'Jutro • 09:00',
    ),
    _DemoPerson(
      animal: _AnimalKind.owl,
      name: 'Ania',
      latestTask: 'Odbierz leki',
      dateLabel: '21.05 • 09:15',
    ),
    _DemoPerson(
      animal: _AnimalKind.bear,
      name: 'Jan',
      latestTask: 'Spacer z psem',
      dateLabel: '20.05 • 14:00',
    ),
    _DemoPerson(
      animal: _AnimalKind.cat,
      name: 'Maria',
      latestTask: 'Przygotuj obiad',
      dateLabel: '19.05 • 12:00',
    ),
    _DemoPerson(
      animal: _AnimalKind.turtle,
      name: 'Piotr',
      latestTask: 'Brak aktywnych zadań',
      dateLabel: '18.05 • 08:30',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xl),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: _backButtonSize,
                  height: _backButtonSize,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    boxShadow: AppShadows.sm,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Wybierz osobę',
                style: AppTextStyles.title,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Komu chcesz przypisać nowe zadanie?',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: AppSpacing.xxl),
              Expanded(
                child: ListView.separated(
                  itemCount: _people.length,
                  separatorBuilder: (context, index) => const SizedBox(
                    height: AppSpacing.md,
                  ),
                  itemBuilder: (context, index) {
                    return _PersonRow(person: _people[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _AnimalKind { rabbit, fox, owl, bear, cat, turtle }

class _DemoPerson {
  final _AnimalKind animal;
  final String name;
  final String latestTask;
  final String dateLabel;

  const _DemoPerson({
    required this.animal,
    required this.name,
    required this.latestTask,
    required this.dateLabel,
  });
}

class _PersonRow extends StatefulWidget {
  final _DemoPerson person;

  const _PersonRow({required this.person});

  @override
  State<_PersonRow> createState() => _PersonRowState();
}

class _PersonRowState extends State<_PersonRow> {
  static const Duration _pressDuration = Duration(milliseconds: 120);

  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final _DemoPerson person = widget.person;

    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: () {},
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: _pressDuration,
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              _AnimalAvatar(kind: person.animal),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.name,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      person.latestTask,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      person.dateLabel,
                      style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                Icons.chevron_right,
                color: AppColors.subtitle,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimalAvatar extends StatelessWidget {
  final _AnimalKind kind;

  const _AnimalAvatar({required this.kind});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(26, 26),
          painter: _AnimalLinePainter(kind: kind),
        ),
      ),
    );
  }
}

/// Minimalist white line-art animals — same stroke style for all avatars.
class _AnimalLinePainter extends CustomPainter {
  final _AnimalKind kind;

  const _AnimalLinePainter({required this.kind});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    switch (kind) {
      case _AnimalKind.rabbit:
        _paintRabbit(canvas, w, h, stroke);
      case _AnimalKind.fox:
        _paintFox(canvas, w, h, stroke);
      case _AnimalKind.owl:
        _paintOwl(canvas, w, h, stroke);
      case _AnimalKind.bear:
        _paintBear(canvas, w, h, stroke);
      case _AnimalKind.cat:
        _paintCat(canvas, w, h, stroke);
      case _AnimalKind.turtle:
        _paintTurtle(canvas, w, h, stroke);
    }
  }

  void _paintRabbit(Canvas canvas, double w, double h, Paint stroke) {
    // Head
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.62),
        width: w * 0.62,
        height: h * 0.55,
      ),
      stroke,
    );
    // Ears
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
    // Nose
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
    // Ear tufts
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
    // Eyes
    canvas.drawCircle(Offset(w * 0.36, h * 0.5), w * 0.12, stroke);
    canvas.drawCircle(Offset(w * 0.64, h * 0.5), w * 0.12, stroke);
    // Beak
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
    // Ears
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
    // Whiskers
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
    // Shell
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.55),
        width: w * 0.72,
        height: h * 0.55,
      ),
      stroke,
    );
    // Shell pattern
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
    // Head
    canvas.drawCircle(Offset(w * 0.5, h * 0.22), w * 0.12, stroke);
    // Legs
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
    return oldDelegate.kind != kind;
  }
}
