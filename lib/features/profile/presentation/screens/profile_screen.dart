import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:velora_app/core/constants/api_constants.dart';
import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/glass_card.dart';
import 'package:velora_app/core/widgets/v_button.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';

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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(dialogContext).velora.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Sign out?',
          style: Theme.of(dialogContext).textTheme.titleLarge,
        ),
        content: Text(
          'You will need your credentials to book another ride.',
          style: Theme.of(dialogContext).textTheme.bodyMedium,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sign out'),
          ),
        ],
      ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return AppShell(
      navIndex: 3,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  decoration: BoxDecoration(
                    color: AppColors.black,
                    borderRadius: BorderRadius.circular(26),
                    border: isDark
                        ? Border.all(
                            color: AppColors.lightBlue.withValues(alpha: 0.2),
                          )
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            'ACCOUNT',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.lightBlue,
                              letterSpacing: 2,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            user == null
                                ? 'GUEST'
                                : 'VELORA ID #${user.id.toString().padLeft(4, '0')}',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.lightBlue.withValues(alpha: 0.6),
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: <Widget>[
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.lightBlue,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                user == null || user.fullName.isEmpty
                                    ? 'V'
                                    : user.fullName
                                          .substring(0, 1)
                                          .toUpperCase(),
                                style: textTheme.headlineMedium?.copyWith(
                                  color: AppColors.white,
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
                                  user?.fullName ?? 'Guest rider',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.headlineSmall?.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  user?.email ?? 'Sign in to see your account',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.lightBlue.withValues(
                                      alpha: 0.75,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (user != null) ...<Widget>[
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _HeroPill(
                              label: (user.role ?? 'RIDER').toUpperCase(),
                              icon: Icons.shield_outlined,
                            ),
                            if (user.createdAt != null)
                              _HeroPill(
                                label: 'Joined ${_shortDate(user.createdAt!)}',
                                icon: Icons.calendar_today_outlined,
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _HeroAction(
                                label: 'My rides',
                                icon: Icons.calendar_month_outlined,
                                onTap: () => context.go('/rentals'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _HeroAction(
                                label: 'Fleet',
                                icon: Icons.pedal_bike_outlined,
                                onTap: () => context.go('/fleet'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (user == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: VButton(
                    label: 'Sign in',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.go('/login'),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SurfaceCard(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Personal details', style: textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Read-only account information.',
                        style: textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ProfileField(
                        icon: Icons.badge_outlined,
                        label: 'Full name',
                        value: user?.fullName ?? '—',
                      ),
                      _ProfileField(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user?.email ?? '—',
                      ),
                      _ProfileField(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: user?.phone ?? 'Not provided',
                      ),
                      _ProfileField(
                        icon: Icons.shield_outlined,
                        label: 'Role',
                        value: user?.role ?? 'USER',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SurfaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: <Widget>[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.dark_mode_outlined,
                          color: isDark
                              ? AppColors.lightBlue
                              : AppColors.accentDeep,
                        ),
                        title: const Text('Dark appearance'),
                        subtitle: const Text('Switch the VELORA canvas'),
                        value: themeMode == ThemeMode.dark,
                        onChanged: (value) => unawaited(
                          ref
                              .read(themeModeProvider.notifier)
                              .set(value ? ThemeMode.dark : ThemeMode.light),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.system_update_outlined,
                          color: isDark
                              ? AppColors.lightBlue
                              : AppColors.accentDeep,
                        ),
                        title: const Text('App updates'),
                        subtitle: const Text('Open the latest Android release'),
                        trailing: const Icon(Icons.open_in_new, size: 18),
                        onTap: _openReleases,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Diagnostics', style: textTheme.titleMedium),
                      const SizedBox(height: 12),
                      _InfoRow(label: 'API', value: ApiConstants.baseUrl),
                      FutureBuilder<PackageInfo>(
                        future: _packageInfo,
                        builder: (context, snapshot) {
                          final info = snapshot.data;
                          return _InfoRow(
                            label: 'Version',
                            value: info == null
                                ? '—'
                                : '${info.version}+${info.buildNumber}',
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (user != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
                  child: VButton(
                    label: 'Sign out',
                    primary: false,
                    color: AppColors.error.withValues(alpha: 0.14),
                    icon: Icons.logout,
                    onPressed: _logout,
                  ),
                ),
              )
            else
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }

  String _shortDate(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lightBlue.withValues(alpha: 0.28)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: AppColors.lightBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.lightBlue, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lightBlue.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.lightBlue.withValues(alpha: 0.22),
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 16, color: AppColors.lightBlue),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AppColors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tile = isDark ? const Color(0xFF1B2931) : AppColors.lightBlue;
    final ink = isDark ? AppColors.lightBlue : AppColors.black;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tile,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(fontSize: 9, letterSpacing: 1.2),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 64,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
