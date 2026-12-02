import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// The floating glass navigation bar.
///
/// Sits above content; screens must reserve [clearance] at the bottom of their
/// scroll views so nothing is ever hidden behind it.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double height = 66;
  static const double bottomMargin = 10;

  static const List<NavDestination> destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: PhosphorIconsRegular.house,
      activeIcon: PhosphorIconsFill.house,
    ),
    NavDestination(
      label: 'Fleet',
      icon: PhosphorIconsRegular.bicycle,
      activeIcon: PhosphorIconsFill.bicycle,
    ),
    NavDestination(
      label: 'Rentals',
      icon: PhosphorIconsRegular.calendarBlank,
      activeIcon: PhosphorIconsFill.calendarBlank,
    ),
    NavDestination(
      label: 'Profile',
      icon: PhosphorIconsRegular.user,
      activeIcon: PhosphorIconsFill.user,
    ),
  ];

  /// Space to reserve under scrollable content.
  static double clearance(BuildContext context) {
    return height + bottomMargin + MediaQuery.paddingOf(context).bottom + 24;
  }

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final reduced = VelMotion.reduced(context);
    final background = velora.isDark ? AppColors.darkRaised : AppColors.ink;

    final bar = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: velora.isDark
              ? AppColors.hairlineDark
              : AppColors.white.withValues(alpha: 0.08),
        ),
        boxShadow: VelShadows.nav(velora.isDark),
      ),
      child: Row(
        children: <Widget>[
          for (var i = 0; i < destinations.length; i++)
            Expanded(
              child: _NavItem(
                destination: destinations[i],
                selected: currentIndex == i,
                onTap: () {
                  if (currentIndex == i) return;
                  unawaited(HapticFeedback.selectionClick());
                  onTap(i);
                },
              ),
            ),
        ],
      ),
    );

    final solid = DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: bar,
    );

    final surface = reduced
        ? solid
        : ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: background.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: bar,
              ),
            ),
          );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: bottomMargin),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: surface,
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final active = dark ? AppColors.sky400 : AppColors.sky400;
    final idle = dark
        ? AppColors.textSecondaryDark
        : AppColors.white.withValues(alpha: 0.55);

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: VelMotion.duration(context, VelMotion.fast),
            curve: VelMotion.curve,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 9),
            padding: EdgeInsets.symmetric(horizontal: selected ? 15 : 12),
            decoration: BoxDecoration(
              color: selected ? active : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 20,
                  color: selected ? AppColors.ink : idle,
                ),
                AnimatedSize(
                  duration: VelMotion.duration(context, VelMotion.fast),
                  curve: VelMotion.curve,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 7),
                          child: Text(
                            destination.label,
                            maxLines: 1,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.ink,
                                  letterSpacing: 0,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
