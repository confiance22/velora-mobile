import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:velora_app/core/theme/app_colors.dart';

void showVeloraToast(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  unawaited(HapticFeedback.mediumImpact());
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            Icon(
              error ? Icons.error_outline : Icons.check_circle_outline,
              color: error ? AppColors.errorOnDark : AppColors.accentOnDark,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
}
