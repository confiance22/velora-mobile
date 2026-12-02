import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

/// A pill segmented control with a sliding ink indicator.
///
/// Used for fleet type filtering and rental tabs. Every segment is an equal
/// tap target so the control stays usable at 320 px and with 1.3x text.
class VelSegmentedControl extends StatelessWidget {
  const VelSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 46,
    this.semanticLabel,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    final dark = velora.isDark;
    final indicator = dark ? AppColors.sky400 : AppColors.ink;
    final selectedText = dark ? AppColors.ink : AppColors.white;
    final index = selectedIndex.clamp(0, labels.length - 1);

    return Semantics(
      label: semanticLabel,
      container: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const pad = 4.0;
          const minSegment = 88.0;
          final available = constraints.maxWidth - pad * 2;
          final equal = available / labels.length;
          final segment = equal < minSegment ? minSegment : equal;
          final contentWidth = segment * labels.length;

          final content = Container(
            height: height,
            width: contentWidth + pad * 2,
            padding: const EdgeInsets.all(pad),
            decoration: BoxDecoration(
              color: velora.surfaceColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: velora.borderColor),
            ),
            child: Stack(
              children: <Widget>[
                AnimatedPositioned(
                  duration: VelMotion.duration(context, VelMotion.fast),
                  curve: VelMotion.curve,
                  left: segment * index,
                  top: 0,
                  bottom: 0,
                  width: segment,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: indicator,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: velora.shadowColor.withValues(alpha: 0.18),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: <Widget>[
                    for (var i = 0; i < labels.length; i++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == index,
                          label: labels[i],
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (i == index) return;
                              HapticFeedback.selectionClick();
                              onChanged(i);
                            },
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: VelMotion.duration(
                                  context,
                                  VelMotion.fast,
                                ),
                                style:
                                    theme.textTheme.labelMedium?.copyWith(
                                      color: i == index
                                          ? selectedText
                                          : velora.textSecondary,
                                      fontSize: 12,
                                      fontWeight: i == index
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ) ??
                                    const TextStyle(fontSize: 12),
                                child: Text(
                                  labels[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );

          if (contentWidth + pad * 2 <= constraints.maxWidth + 0.5) {
            return content;
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: content,
          );
        },
      ),
    );
  }
}
