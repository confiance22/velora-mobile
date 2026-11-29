import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:velora_app/core/constants/api_constants.dart';
import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/theme/app_colors.dart';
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
        backgroundColor: AppColors.lightBlue,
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

    return AppShell(
      navIndex: 3,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Profile',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your VELORA account and preferences.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SurfaceCard(
                  accentColor: AppColors.greenDeep.withValues(alpha: 0.32),
                  child: user == null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Icon(
                              Icons.person_off_outlined,
                              size: 44,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'You are browsing as a guest.',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            VButton(
                              label: 'Sign in',
                              onPressed: () => context.go('/login'),
                            ),
                          ],
                        )
                      : Column(
                          children: <Widget>[
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: AppColors.green.withValues(
                                alpha: 0.16,
                              ),
                              child: Text(
                                user.fullName.isEmpty
                                    ? 'V'
                                    : user.fullName
                                          .substring(0, 1)
                                          .toUpperCase(),
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(color: AppColors.green),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              user.fullName,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 18),
                            _ProfileField(
                              icon: Icons.badge_outlined,
                              label: 'Full name',
                              value: user.fullName,
                            ),
                            _ProfileField(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              value: user.email,
                            ),
                            _ProfileField(
                              icon: Icons.phone_outlined,
                              label: 'Phone',
                              value: user.phone ?? 'Not provided',
                            ),
                            _ProfileField(
                              icon: Icons.shield_outlined,
                              label: 'Role',
                              value: user.role ?? 'USER',
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Profile details are read-only until the backend exposes an update endpoint.',
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: SurfaceCard(
                  child: Column(
                    children: <Widget>[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.dark_mode_outlined,
                          color: AppColors.blue,
                        ),
                        title: const Text('Dark appearance'),
                        subtitle: const Text('Luxury midnight theme'),
                        value: themeMode == ThemeMode.dark,
                        onChanged: (value) => unawaited(
                          ref
                              .read(themeModeProvider.notifier)
                              .set(value ? ThemeMode.dark : ThemeMode.light),
                        ),
                      ),
                      const Divider(height: 1, color: Color(0x22FFFFFF)),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.system_update,
                          color: AppColors.green,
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
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Diagnostics',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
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
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                  child: VButton(
                    label: 'Sign out',
                    primary: false,
                    color: AppColors.error.withValues(alpha: 0.18),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 72,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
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
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
