import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/theme/app_colors.dart';

void main() {
  group('VELORA visual system', () {
    test('uses only black, white and light-blue brand surfaces', () {
      expect(AppColors.black, const Color(0xFF080B0D));
      expect(AppColors.white, const Color(0xFFFFFFFF));
      expect(AppColors.lightBlue, const Color(0xFFE3F4FF));
      expect(AppColors.accent, AppColors.blueDeep);
      expect(AppColors.accentOnDark, AppColors.blue);
      expect(AppColors.success, AppColors.blueDeep);
      expect(AppColors.warning, AppColors.blueDeep);
    });

    test('keeps semantic errors red instead of reusing the accent', () {
      expect(AppColors.error, isNot(AppColors.accent));
      expect(AppColors.error.value, 0xFFC9372C);
    });
  });
}
