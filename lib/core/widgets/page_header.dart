import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                eyebrow.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 6),
              Text(title, style: Theme.of(context).textTheme.displaySmall),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 5),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: velora.mutedColor),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 12),
          trailing!,
        ] else
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(bottom: 8),
            color: AppColors.accent,
          ),
      ],
    );
  }
}
