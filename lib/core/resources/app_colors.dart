import 'package:flutter/material.dart';

abstract class AppColors {
  // Brand
  static const Color primaryColor = Color(0xFF4F46E5);
  static const Color primaryLightColor = Color(0xFFEEF2FF);

  // Surfaces
  static const Color backgroundColor = Color(0xFFF6F7FB);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color transparentColor = Colors.transparent;
  static const Color borderColor = Color(0xFFE5E7EB);

  // Text
  static const Color textPrimaryColor = Color(0xFF1F2937);
  static const Color textSecondaryColor = Color(0xFF6B7280);

  // Feedback
  static const Color errorColor = Color(0xFFDC2626);
  static const Color errorLightColor = Color(0xFFFEF2F2);
  static const Color warningColor = Color(0xFF92400E);
  static const Color warningLightColor = Color(0xFFFFFBEB);
  static const Color warningBorderColor = Color(0xFFFDE68A);
  static const Color successColor = Color(0xFF16A34A);

  // Dark palette.
  static const Color darkPrimaryColor = Color(0xFFA5B4FC);
  static const Color darkPrimaryLightColor = Color(0xFF29345B);
  static const Color darkBackgroundColor = Color(0xFF101522);
  static const Color darkSurfaceColor = Color(0xFF1B2333);
  static const Color darkWhiteColor = Color(0xFF18213D);
  static const Color darkBorderColor = Color(0xFF37445A);
  static const Color darkTextPrimaryColor = Color(0xFFF1F5F9);
  static const Color darkTextSecondaryColor = Color(0xFFB5C1D2);
  static const Color darkErrorColor = Color(0xFFFCA5A5);
  static const Color darkErrorLightColor = Color(0xFF47252D);
  static const Color darkWarningColor = Color(0xFFFCD68A);
  static const Color darkWarningLightColor = Color(0xFF40341F);
  static const Color darkWarningBorderColor = Color(0xFF72552D);
  static const Color darkSuccessColor = Color(0xFF86EFAC);

  static AppPalette of(BuildContext context) =>
      AppPalette(Theme.of(context).brightness == Brightness.dark);
}

class AppPalette {
  final bool isDark;
  const AppPalette(this.isDark);
  Color get primaryColor => isDark ? AppColors.darkPrimaryColor : AppColors.primaryColor;
  Color get primaryLightColor => isDark ? AppColors.darkPrimaryLightColor : AppColors.primaryLightColor;
  Color get backgroundColor => isDark ? AppColors.darkBackgroundColor : AppColors.backgroundColor;
  Color get surfaceColor => isDark ? AppColors.darkSurfaceColor : AppColors.surfaceColor;
  Color get whiteColor => isDark ? AppColors.darkWhiteColor : AppColors.whiteColor;
  Color get borderColor => isDark ? AppColors.darkBorderColor : AppColors.borderColor;
  Color get textPrimaryColor => isDark ? AppColors.darkTextPrimaryColor : AppColors.textPrimaryColor;
  Color get textSecondaryColor => isDark ? AppColors.darkTextSecondaryColor : AppColors.textSecondaryColor;
  Color get errorColor => isDark ? AppColors.darkErrorColor : AppColors.errorColor;
  Color get errorLightColor => isDark ? AppColors.darkErrorLightColor : AppColors.errorLightColor;
  Color get warningColor => isDark ? AppColors.darkWarningColor : AppColors.warningColor;
  Color get warningLightColor => isDark ? AppColors.darkWarningLightColor : AppColors.warningLightColor;
  Color get warningBorderColor => isDark ? AppColors.darkWarningBorderColor : AppColors.warningBorderColor;
  Color get successColor => isDark ? AppColors.darkSuccessColor : AppColors.successColor;
}
