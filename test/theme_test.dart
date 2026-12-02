import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/theme/app_colors.dart';

void main() {
  group('VELORA visual system', () {
    test('uses ink, white and the light-blue ramp for brand surfaces', () {
      expect(AppColors.ink, const Color(0xFF05080B));
      expect(AppColors.white, const Color(0xFFFFFFFF));
      expect(AppColors.iceTop, const Color(0xFFF3F9FF));
      expect(AppColors.iceBottom, const Color(0xFFDCEEFF));
      expect(AppColors.sky400, const Color(0xFF5CC8FF));
      expect(AppColors.sky500, const Color(0xFF2CA9F0));
      expect(AppColors.sky600, const Color(0xFF0C86CC));
    });

    test('keeps semantic colours distinct from the brand accent', () {
      expect(AppColors.success, const Color(0xFF16C784));
      expect(AppColors.warning, const Color(0xFFF5A524));
      expect(AppColors.danger, const Color(0xFFF0443A));
      expect(AppColors.accent, isNot(AppColors.success));
      expect(AppColors.accent, isNot(AppColors.warning));
      expect(AppColors.accent, isNot(AppColors.danger));
    });
  });
}
