import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Layered, blue-tinted elevation. Never the default Material grey.
class VelShadows {
  const VelShadows._();

  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: Color(0x241286CC), blurRadius: 32, offset: Offset(0, 12)),
    BoxShadow(color: Color(0x0F05080B), blurRadius: 6, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> raised = <BoxShadow>[
    BoxShadow(color: Color(0x291286CC), blurRadius: 42, offset: Offset(0, 18)),
    BoxShadow(color: Color(0x1405080B), blurRadius: 8, offset: Offset(0, 3)),
  ];

  static const List<BoxShadow> ink = <BoxShadow>[
    BoxShadow(color: Color(0x4D05080B), blurRadius: 40, offset: Offset(0, 20)),
    BoxShadow(color: Color(0x1F2CA9F0), blurRadius: 60, offset: Offset(0, 8)),
  ];

  static List<BoxShadow> glow([Color color = AppColors.sky500]) {
    return <BoxShadow>[
      BoxShadow(
        color: color.withValues(alpha: 0.35),
        blurRadius: 32,
        spreadRadius: 2,
      ),
    ];
  }

  static List<BoxShadow> nav(bool isDark) {
    return <BoxShadow>[
      BoxShadow(
        color: isDark ? const Color(0x99000000) : const Color(0x2905080B),
        blurRadius: 30,
        offset: const Offset(0, 12),
      ),
      if (!isDark)
        const BoxShadow(
          color: Color(0x1F1286CC),
          blurRadius: 40,
          offset: Offset(0, 18),
        ),
    ];
  }
}
