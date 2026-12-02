import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/theme_extension.dart';

/// Section title with an optional subtitle and trailing action.
///
/// Deliberately rule-free: rhythm comes from spacing, not dividers.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.onAction,
    this.actionIcon = PhosphorIconsRegular.arrowRight,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;
  final IconData actionIcon;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 21,
                    height: 1.1,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: velora.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: velora.accentStrong,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    action!,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: velora.accentStrong,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(actionIcon, size: 14, color: velora.accentStrong),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A small uppercase label used above groups of content.
class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: color ?? velora.textSecondary,
        letterSpacing: 1.8,
        fontSize: 10.5,
      ),
    );
  }
}
