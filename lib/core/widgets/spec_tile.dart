import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/color_utils.dart';

/// One human-readable line from a bike's raw spec map.
@immutable
class SpecEntry {
  const SpecEntry({
    required this.key,
    required this.label,
    required this.value,
    required this.icon,
    this.unit,
    this.hex,
  });

  final String key;
  final String label;
  final String value;
  final String? unit;
  final IconData icon;
  final String? hex;

  bool get isColour => hex != null;
}

/// Translates the backend's raw spec keys into display copy.
///
/// Unknown but sensible keys are humanised; internal keys are dropped.
class SpecMapper {
  const SpecMapper._();

  static const List<String> _order = <String>[
    'overallLength',
    'totalHeight',
    'wheelbase',
    'wheelDiameter',
    'tireWidth',
    'handlebarWidth',
    'stemLength',
    'saddleHeight',
    'saddleLength',
    'crankLength',
    'bottomBracketHeight',
    'headTubeAngle',
    'seatTubeAngle',
    'brakeRotorDiameter',
    'batterySegments',
  ];

  static const Map<String, String> _labels = <String, String>{
    'overallLength': 'Overall length',
    'totalHeight': 'Total height',
    'wheelbase': 'Wheelbase',
    'wheelDiameter': 'Wheel diameter',
    'tireWidth': 'Tyre width',
    'handlebarWidth': 'Handlebar width',
    'stemLength': 'Stem length',
    'saddleHeight': 'Saddle height',
    'saddleLength': 'Saddle length',
    'crankLength': 'Crank length',
    'bottomBracketHeight': 'Bracket height',
    'headTubeAngle': 'Head tube angle',
    'seatTubeAngle': 'Seat tube angle',
    'brakeRotorDiameter': 'Brake rotor',
    'batterySegments': 'Battery cells',
    'frameColor': 'Frame colour',
    'accentColor': 'Accent colour',
  };

  static const Map<String, IconData> _icons = <String, IconData>{
    'overallLength': PhosphorIconsRegular.ruler,
    'totalHeight': PhosphorIconsRegular.ruler,
    'wheelbase': PhosphorIconsRegular.arrowsHorizontal,
    'wheelDiameter': PhosphorIconsRegular.tire,
    'tireWidth': PhosphorIconsRegular.tire,
    'handlebarWidth': PhosphorIconsRegular.arrowsHorizontal,
    'stemLength': PhosphorIconsRegular.path,
    'saddleHeight': PhosphorIconsRegular.seat,
    'saddleLength': PhosphorIconsRegular.seat,
    'crankLength': PhosphorIconsRegular.gear,
    'bottomBracketHeight': PhosphorIconsRegular.ruler,
    'headTubeAngle': PhosphorIconsRegular.gauge,
    'seatTubeAngle': PhosphorIconsRegular.gauge,
    'brakeRotorDiameter': PhosphorIconsRegular.circle,
    'batterySegments': PhosphorIconsRegular.batteryFull,
  };

  static const Set<String> _colours = <String>{'frameColor', 'accentColor'};

  static const Set<String> _internal = <String>{
    'id',
    'url',
    'uuid',
    'token',
    'secret',
    'debug',
    'internal',
    'raw',
    'sku',
    'slug',
    'version',
  };

  static final RegExp _number = RegExp(r'-?\d+(?:\.\d+)?');

  static List<SpecEntry> map(Map<String, String> specs) {
    final entries = <SpecEntry>[];

    for (final key in _order) {
      final raw = specs[key]?.trim();
      if (raw == null || raw.isEmpty) continue;
      entries.add(_numeric(key, raw));
    }

    for (final entry in specs.entries) {
      if (_order.contains(entry.key) || _colours.contains(entry.key)) continue;
      final lower = entry.key.toLowerCase();
      if (_internal.any(lower.contains)) continue;
      final raw = entry.value.trim();
      if (raw.isEmpty) continue;
      entries.add(
        SpecEntry(
          key: entry.key,
          label: _humanise(entry.key),
          value: raw,
          icon: PhosphorIconsRegular.info,
        ),
      );
    }

    return entries;
  }

  /// Frame and accent colours are handled separately so they render as swatches.
  static List<SpecEntry> colours(Map<String, String> specs) {
    return <SpecEntry>[
      for (final key in _colours)
        if ((specs[key] ?? '').trim().isNotEmpty)
          SpecEntry(
            key: key,
            label: _labels[key]!,
            value: (specs[key] ?? '').trim().toUpperCase(),
            icon: PhosphorIconsRegular.palette,
            hex: (specs[key] ?? '').trim(),
          ),
    ];
  }

  static SpecEntry _numeric(String key, String raw) {
    final match = _number.firstMatch(raw);
    final label = _labels[key] ?? _humanise(key);
    final icon = _icons[key] ?? PhosphorIconsRegular.ruler;
    if (match == null) {
      return SpecEntry(key: key, label: label, value: raw, icon: icon);
    }
    final value = double.tryParse(match.group(0)!) ?? 0;
    final lower = raw.toLowerCase();

    if (key == 'headTubeAngle' || key == 'seatTubeAngle') {
      return SpecEntry(
        key: key,
        label: label,
        value: _trim(value),
        unit: '°',
        icon: icon,
      );
    }

    if (key == 'batterySegments') {
      return SpecEntry(
        key: key,
        label: label,
        value: _trim(value),
        unit: value == 1 ? 'cell' : 'cells',
        icon: icon,
      );
    }

    if (key == 'wheelDiameter' && lower.contains('in')) {
      final inches = _number
          .allMatches(raw)
          .map((m) => double.tryParse(m.group(0)!))
          .whereType<double>()
          .last;
      return SpecEntry(
        key: key,
        label: label,
        value: _trim(inches),
        unit: 'in',
        icon: icon,
      );
    }

    if (lower.contains('mm')) {
      return SpecEntry(
        key: key,
        label: label,
        value: _trim(value),
        unit: 'mm',
        icon: icon,
      );
    }

    // Metres read better as centimetres at this scale.
    return SpecEntry(
      key: key,
      label: label,
      value: _trim(value * 100),
      unit: 'cm',
      icon: icon,
    );
  }

  static String _trim(double value) {
    if ((value - value.roundToDouble()).abs() < 0.05) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String _humanise(String key) {
    final spaced = key
        .replaceAllMapped(
          RegExp('([a-z0-9])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        )
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .trim();
    if (spaced.isEmpty) return key;
    return spaced[0].toUpperCase() + spaced.substring(1).toLowerCase();
  }
}

/// A compact label/value tile for the spec grid.
class SpecTile extends StatelessWidget {
  const SpecTile({super.key, required this.entry, this.compact = false});

  final SpecEntry entry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 12 : 14,
      ),
      decoration: BoxDecoration(
        color: velora.raisedColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: velora.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                entry.icon,
                size: 14,
                color: velora.isDark ? AppColors.sky400 : AppColors.sky600,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  entry.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: velora.textSecondary,
                    letterSpacing: 0.8,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 10),
          if (entry.isColour)
            _Swatch(hex: entry.hex!)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Flexible(
                  child: Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: compact ? 17 : 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      height: 1,
                      color: velora.textPrimary,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
                if (entry.unit != null) ...<Widget>[
                  const SizedBox(width: 3),
                  Text(
                    entry.unit!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: velora.textSecondary,
                      letterSpacing: 0,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.hex});

  final String hex;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final colour = ColorUtils.fromHex(hex, fallback: AppColors.sky400);
    return Row(
      children: <Widget>[
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: colour,
            shape: BoxShape.circle,
            border: Border.all(color: velora.borderColor),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            hex.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: velora.textSecondary, letterSpacing: 0.4),
          ),
        ),
      ],
    );
  }
}
