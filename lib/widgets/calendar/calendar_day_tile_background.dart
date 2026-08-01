import 'package:flutter/material.dart';
import 'package:vamos_app/data/calendar_tile_background_demo.dart';

class CalendarDayTileBackground extends StatelessWidget {
  const CalendarDayTileBackground({super.key});

  static const double _overlayOpacity = 0.28;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              CalendarTileBackgroundDemo.assetPath,
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: _overlayOpacity * 0.55),
                    Colors.white.withValues(alpha: _overlayOpacity),
                    Colors.black.withValues(alpha: _overlayOpacity * 0.35),
                  ],
                  stops: const <double>[0.0, 0.45, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
