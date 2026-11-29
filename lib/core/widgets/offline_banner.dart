import 'package:flutter/material.dart';

import 'package:velora_app/core/network/network_status.dart';
import 'package:velora_app/core/theme/app_colors.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: offlineNotifier,
      builder: (context, offline, _) {
        if (!offline) return const SizedBox.shrink();
        return Material(
          color: AppColors.black,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              child: Row(
                children: <Widget>[
                  Container(width: 7, height: 7, color: AppColors.accent),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.wifi_off,
                    size: 15,
                    color: AppColors.lightBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Offline — showing the last known data',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.lightBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
