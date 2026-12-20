import 'package:contacts_manager_app/core/constants/ui_constants.dart';

/// Pure form validators. They intentionally do not depend on BuildContext so
/// they can be reused by forms and unit-tested without localization widgets.
abstract final class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]*[a-zA-Z0-9])?)+$",
  );
  static final RegExp _passwordRegex = RegExp(r'^(?=.*[a-zA-Z])(?=.*[0-9])');
  static final RegExp _userNameRegex = RegExp(
    r'^[a-zA-Z\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF][a-zA-Z0-9,.\- \u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]*$',
  );
  static final RegExp _phoneCharacters = RegExp(r'^\+?[0-9() .-]+$');
  static final RegExp _nonDigits = RegExp(r'\D');

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.requiredField;
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.requiredField;
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return UiConstants.validEmail;
    }
    return null;
  }

  /// Accepts common international phone formatting, but requires 7–15 digits.
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.requiredField;
    }
    final phone = value.trim();
    final digits = phone.replaceAll(_nonDigits, '');
    if (!_phoneCharacters.hasMatch(phone) ||
        digits.length < 7 ||
        digits.length > 15) {
      return UiConstants.validPhone;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.requiredField;
    }
    if (value.length < 8 || !_passwordRegex.hasMatch(value.trim())) {
      return UiConstants.validPassword;
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.requiredField;
    }
    if (value.trim() != password?.trim()) {
      return UiConstants.passwordsMismatch;
    }
    return null;
  }

  static String? validateUserName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return UiConstants.requiredField;
    }
    if (!_userNameRegex.hasMatch(value.trim())) {
      return UiConstants.validUserName;
    }
    return null;
  }
}
