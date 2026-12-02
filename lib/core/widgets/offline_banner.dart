import 'package:flutter/material.dart';

import 'package:velora_app/core/network/network_status.dart';
import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

/// A push-down connectivity banner.
///
/// It stays invisible until a real request fails with a network error. Any
/// HTTP response clears it, and the transition back to online shows a toast.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _wasOffline = false;

  @override
  void initState() {
    super.initState();
    offlineNotifier.addListener(_onStatusChanged);
  }

  @override
  void dispose() {
    offlineNotifier.removeListener(_onStatusChanged);
    super.dispose();
  }

  void _onStatusChanged() {
    if (offlineNotifier.value) {
      _wasOffline = true;
      return;
    }
    if (!_wasOffline) return;
    _wasOffline = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Back online'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;

    return ValueListenableBuilder<bool>(
      valueListenable: offlineNotifier,
      builder: (context, offline, _) {
        return AnimatedSize(
          duration: VelMotion.duration(context, VelMotion.fast),
          curve: VelMotion.curve,
          alignment: Alignment.topCenter,
          clipBehavior: Clip.antiAlias,
          child: offline
              ? Material(
                  color: velora.isDark
                      ? AppColors.darkSurface
                      : AppColors.iceTop,
                  elevation: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.sky500,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.wifi_off,
                            size: 16,
                            color: AppColors.sky600,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Offline — showing the last known data',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: velora.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity, height: 0),
        );
      },
    );
  }
}
