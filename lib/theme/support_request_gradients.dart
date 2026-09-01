import 'package:flutter/material.dart';

/// Pastel Vamos support-card gradients (no yellow, no neon, no fade to white).
abstract final class SupportRequestGradients {
  static const List<LinearGradient> palette = <LinearGradient>[
    // 1 — jasny błękit → lawenda → pastelowy róż
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFFD9F4FF),
        Color(0xFFDCCBFF),
        Color(0xFFFFD8E8),
      ],
    ),
    // 2 — pastelowa mięta → błękit → lawenda
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFFDDF7EC),
        Color(0xFFCDEBFF),
        Color(0xFFE1D5FF),
      ],
    ),
    // 3 — lawenda → błękit → róż
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFFE4D9FF),
        Color(0xFFD7E7FF),
        Color(0xFFFFD8EC),
      ],
    ),
    // 4 — jasny turkus → niebieski → fiolet
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFFD4F1F4),
        Color(0xFFC9DEFF),
        Color(0xFFE5D5FF),
      ],
    ),
    // 5 — pastelowy róż → lawenda → błękit
    LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFFFFE0EC),
        Color(0xFFE3D5FF),
        Color(0xFFCFE7FF),
      ],
    ),
  ];

  /// Stable palette index from a person/request id. Never random.
  static int indexForId(String? id) {
    if (id == null || id.isEmpty) {
      return 0;
    }
    int hash = 0;
    for (int i = 0; i < id.length; i++) {
      hash = 0x1fffffff & (hash + id.codeUnitAt(i));
      hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
      hash ^= hash >> 6;
    }
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    hash ^= hash >> 11;
    hash = 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
    return hash.abs() % palette.length;
  }

  static int clampIndex(int index) {
    final int n = palette.length;
    if (n <= 0) {
      return 0;
    }
    return ((index % n) + n) % n;
  }

  static LinearGradient forIndex(int index) => palette[clampIndex(index)];

  /// Deterministic gradient from a stable id (person or request). Never random.
  static LinearGradient forId(String? id) => forIndex(indexForId(id));

  /// Readable on-white accent of the same palette variant (same hues, lower lightness).
  static LinearGradient accentForIndex(int index) {
    final LinearGradient source = forIndex(index);
    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: source.colors
          .map(_accentColor)
          .toList(growable: false),
    );
  }

  static Color iconColorForIndex(int index) {
    final List<Color> colors = accentForIndex(index).colors;
    if (colors.length >= 2) {
      return colors[1];
    }
    return colors.first;
  }

  static Color _accentColor(Color color) {
    final HSLColor hsl = HSLColor.fromColor(color);
    final double lightness = (hsl.lightness * 0.55).clamp(0.38, 0.62);
    final double saturation = (hsl.saturation * 0.85).clamp(0.32, 0.52);
    return hsl.withLightness(lightness).withSaturation(saturation).toColor();
  }
}
