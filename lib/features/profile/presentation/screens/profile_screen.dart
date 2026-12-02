import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/floating_nav_bar.dart';
import 'package:velora_app/core/widgets/section_header.dart';
import 'package:velora_app/core/widgets/segmented_control.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
import 'package:velora_app/core/widgets/vel_sheet.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';
import 'package:velora_app/features/booking/presentation/providers/booking_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<PackageInfo>? _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
  }

  void _navigate(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/fleet');
      case 2:
        context.go('/rentals');
      case 3:
        context.go('/profile');
    }
  }

  Future<void> _logout() async {
    final confirmed = await showVelSheet<bool>(
      context: context,
      builder: (_) => const _LogoutSheet(),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
    if (!mounted) return;
    context.go('/login');
  }

  Future<void> _openReleases() async {
    final uri = Uri.parse(
      'https://github.com/confiance22/velora-mobile/releases/latest',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the releases page.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final themeMode = ref.watch(themeModeProvider);
    final velora = Theme.of(context).velora;
    final reduced = VelMotion.reduced(context);

    // Guests have no rentals endpoint; keep the hero honest without a 401.
    final bookings = user == null
        ? const AsyncValue<List<Booking>>.data(<Booking>[])
        : ref.watch(myBookingsProvider);
    final summary = bookings.maybeWhen(
      data: _RideSummary.fromBookings,
      orElse: () => null,
    );
    final statsLoading = bookings.isLoading && user != null;

    final initial = user?.fullName.trim().isEmpty ?? true
        ? 'V'
        : user!.fullName.trim().substring(0, 1).toUpperCase();

    return AppShell(
      navIndex: 3,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Profile',
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                        ),
                        _MemberPill(isGuest: user == null),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your rider identity, ride history and app settings.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: velora.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _HeroCard(
                  name: user?.fullName ?? 'Guest rider',
                  email: user?.email ?? 'Sign in to see your account',
                  initial: initial,
                  userId: user?.id,
                  role: user?.role,
                  createdAt: user?.createdAt,
                  summary: summary,
                  loading: statsLoading,
                  isGuest: user == null,
                  onRides: () => context.go('/rentals'),
                  onSignIn: () => context.go('/login'),
                ).animate().fadeIn(
                  duration: reduced ? Duration.zero : VelMotion.standard,
                ),
              ),
            ),
            if (user != null) ...<Widget>[
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: SectionHeader(
                    title: 'Account details',
                    subtitle: 'What the workshop has on file',
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: VelCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    child: Column(
                      children: <Widget>[
                        _InfoRow(
                          icon: PhosphorIconsRegular.user,
                          label: 'Full name',
                          value: user.fullName,
                        ),
                        _InfoRow(
                          icon: PhosphorIconsRegular.envelope,
                          label: 'Email',
                          value: user.email,
                        ),
                        _InfoRow(
                          icon: PhosphorIconsRegular.phone,
                          label: 'Phone',
                          value: user.phone?.trim().isNotEmpty ?? false
                              ? user.phone!
                              : 'Not provided',
                          muted: user.phone?.trim().isEmpty ?? true,
                        ),
                        _InfoRow(
                          icon: PhosphorIconsRegular.calendarBlank,
                          label: 'Member since',
                          value: _displayDate(user.createdAt),
                          last: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                  title: 'Appearance',
                  subtitle: 'The app follows your choice everywhere',
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: VelCard(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          _IconTile(
                            icon: themeMode == ThemeMode.dark
                                ? PhosphorIconsRegular.moon
                                : themeMode == ThemeMode.system
                                ? PhosphorIconsRegular.gear
                                : PhosphorIconsRegular.sun,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  _themeLabel(themeMode),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Match the system or pin a canvas.',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: velora.textSecondary,
                                        fontSize: 12,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      VelSegmentedControl(
                        semanticLabel: 'Theme mode',
                        labels: const <String>['Light', 'System', 'Dark'],
                        selectedIndex: switch (themeMode) {
                          ThemeMode.light => 0,
                          ThemeMode.system => 1,
                          ThemeMode.dark => 2,
                        },
                        onChanged: (index) {
                          unawaited(HapticFeedback.selectionClick());
                          final mode = switch (index) {
                            0 => ThemeMode.light,
                            1 => ThemeMode.system,
                            _ => ThemeMode.dark,
                          };
                          unawaited(
                            ref.read(themeModeProvider.notifier).set(mode),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                  title: 'Rides & support',
                  subtitle: 'Everything a rider needs',
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: VelCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  child: Column(
                    children: <Widget>[
                      _LinkRow(
                        icon: PhosphorIconsRegular.bicycle,
                        label: 'My rentals',
                        subtitle: 'Upcoming, active and past rides',
                        onTap: () => context.go('/rentals'),
                      ),
                      _LinkRow(
                        icon: PhosphorIconsRegular.path,
                        label: 'Explore the fleet',
                        subtitle: 'Every model, spec and paint finish',
                        onTap: () => context.go('/fleet'),
                      ),
                      _LinkRow(
                        icon: PhosphorIconsRegular.arrowSquareOut,
                        label: 'App updates',
                        subtitle: 'Open the latest Android release',
                        onTap: _openReleases,
                        last: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(title: 'About'),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: VelCard(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const _IconTile(icon: PhosphorIconsRegular.tag),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Velora for Android',
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium,
                            ),
                          ),
                          FutureBuilder<PackageInfo>(
                            future: _packageInfo,
                            builder: (context, snapshot) {
                              final info = snapshot.data;
                              return Text(
                                info == null
                                    ? '—'
                                    : 'v${info.version}+${info.buildNumber}',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: velora.textSecondary,
                                      letterSpacing: 0,
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(height: 1, color: velora.borderColor),
                      const SizedBox(height: 16),
                      Text(
                        'Designed and engineered for city riders. Every ride '
                        'keeps the same geometry, finish and feel you pick in '
                        'the app.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: velora.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
                child: user == null
                    ? VelButton(
                        label: 'Sign in to your account',
                        icon: PhosphorIconsRegular.signIn,
                        onPressed: () => context.go('/login'),
                      )
                    : _SignOutCard(onTap: _logout),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  34,
                  20,
                  FloatingNavBar.clearance(context) + 20,
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      'VELORA',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: velora.textSecondary,
                        letterSpacing: 6,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ride the future of the city',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: velora.mutedColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: reduced ? Duration.zero : VelMotion.fast);
  }

  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Light canvas',
      ThemeMode.system => 'System canvas',
      ThemeMode.dark => 'Dark canvas',
    };
  }

  String _displayDate(String? value) {
    if (value == null || value.isEmpty) return '—';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[parsed.month - 1]} ${parsed.year}';
  }
}

/// Aggregated ride facts derived from the rider's booking list.
class _RideSummary {
  const _RideSummary({
    required this.rides,
    required this.hours,
    required this.spent,
  });

  final int rides;
  final double hours;
  final double spent;

  factory _RideSummary.fromBookings(List<Booking> bookings) {
    final counted = bookings
        .where((booking) => booking.bookingStatus != BookingStatus.cancelled)
        .toList();
    final minutes = counted.fold<int>(
      0,
      (sum, booking) =>
          sum + booking.endTime.difference(booking.startTime).inMinutes,
    );
    return _RideSummary(
      rides: counted.length,
      hours: minutes / 60,
      spent: counted.fold<double>(0, (sum, booking) => sum + booking.totalPrice),
    );
  }

  String get ridesLabel => '$rides';
  String get hoursLabel => hours >= 10
      ? '${hours.round()}h'
      : hours <= 0
      ? '0h'
      : '${hours.toStringAsFixed(1)}h';
  String get spentLabel => '\$${spent.toStringAsFixed(0)}';
}

class _MemberPill extends StatelessWidget {
  const _MemberPill({required this.isGuest});

  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: velora.accentSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: velora.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isGuest
                ? PhosphorIconsRegular.userCircle
                : PhosphorIconsRegular.sparkle,
            size: 13,
            color: velora.accentStrong,
          ),
          const SizedBox(width: 6),
          Text(
            isGuest ? 'GUEST' : 'MEMBER',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: velora.accentStrong,
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.name,
    required this.email,
    required this.initial,
    required this.userId,
    required this.role,
    required this.createdAt,
    required this.summary,
    required this.loading,
    required this.isGuest,
    required this.onRides,
    required this.onSignIn,
  });

  final String name;
  final String email;
  final String initial;
  final int? userId;
  final String? role;
  final String? createdAt;
  final _RideSummary? summary;
  final bool loading;
  final bool isGuest;
  final VoidCallback onRides;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return VelCard(
      ink: true,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Overline('RIDER PROFILE', color: AppColors.sky400),
              const Spacer(),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withValues(alpha: 0.06),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: const Icon(
                  PhosphorIconsRegular.lightning,
                  size: 15,
                  color: AppColors.sky400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[AppColors.sky400, AppColors.sky600],
                  ),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.24),
                    width: 1.5,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.sky400.withValues(alpha: 0.3),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.sky200,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isGuest && userId != null) ...<Widget>[
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _HeroPill(
                  label: (role ?? 'RIDER').toUpperCase(),
                  icon: PhosphorIconsRegular.shieldCheck,
                ),
                _HeroPill(
                  label: 'ID #${userId.toString().padLeft(4, '0')}',
                  icon: PhosphorIconsRegular.userCircle,
                ),
                if (createdAt != null)
                  _HeroPill(
                    label: 'Joined ${_shortDate(createdAt!)}',
                    icon: PhosphorIconsRegular.calendarBlank,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _HeroStats(summary: summary, loading: loading),
            const SizedBox(height: 14),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onRides,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'View all rides',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.sky400,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        PhosphorIconsRegular.arrowRight,
                        size: 14,
                        color: AppColors.sky400,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (isGuest) ...<Widget>[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Your ride history lives here',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to see past rides, active rentals and spend.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  VelButton(
                    label: 'Sign in',
                    icon: PhosphorIconsRegular.signIn,
                    onPressed: onSignIn,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _shortDate(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
  }
}

class _HeroStats extends StatelessWidget {
  const _HeroStats({required this.summary, required this.loading});

  final _RideSummary? summary;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final value = loading ? '—' : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.09)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _HeroStat(
              value: value ?? summary?.ridesLabel ?? '0',
              label: 'RIDES',
            ),
          ),
          const _HeroStatDivider(),
          Expanded(
            child: _HeroStat(
              value: value ?? summary?.hoursLabel ?? '0h',
              label: 'RIDE TIME',
            ),
          ),
          const _HeroStatDivider(),
          Expanded(
            child: _HeroStat(
              value: value ?? summary?.spentLabel ?? '\$0',
              label: 'TOTAL SPENT',
              accent: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.value,
    required this.label,
    this.accent = false,
  });

  final String value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.displaySmall?.copyWith(
            color: accent ? AppColors.sky400 : AppColors.white,
            fontSize: 22,
            height: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.white.withValues(alpha: 0.55),
            fontSize: 8.5,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class _HeroStatDivider extends StatelessWidget {
  const _HeroStatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: AppColors.white.withValues(alpha: 0.12),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: AppColors.sky400),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.sky100,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: velora.accentSoft,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, size: 18, color: velora.accentStrong),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.muted = false,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool muted;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: <Widget>[
              _IconTile(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        letterSpacing: 1.2,
                        color: velora.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        height: 1.25,
                        color: muted
                            ? velora.textSecondary
                            : velora.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!last) Container(height: 1, color: velora.borderColor),
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;

    return Column(
      children: <Widget>[
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              onTap();
            },
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: <Widget>[
                    _IconTile(icon: icon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            label,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: velora.textSecondary,
                                  fontSize: 12,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      PhosphorIconsRegular.caretRight,
                      size: 16,
                      color: velora.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!last) Container(height: 1, color: velora.borderColor),
      ],
    );
  }
}

class _SignOutCard extends StatelessWidget {
  const _SignOutCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;

    return VelCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              PhosphorIconsRegular.signOut,
              size: 18,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Sign out',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'You will need your credentials to book again.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: velora.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            PhosphorIconsRegular.caretRight,
            size: 16,
            color: velora.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _LogoutSheet extends StatelessWidget {
  const _LogoutSheet();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            PhosphorIconsRegular.signOut,
            color: AppColors.danger,
            size: 25,
          ),
        ),
        const SizedBox(height: 20),
        Text('Sign out?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'You will need your credentials to book another ride.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).velora.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 26),
        Row(
          children: <Widget>[
            Expanded(
              child: VelButton(
                label: 'Stay',
                style: VelButtonStyle.secondary,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: VelButton(
                label: 'Sign out',
                style: VelButtonStyle.danger,
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
