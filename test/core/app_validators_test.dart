import 'package:contacts_manager_app/core/constants/ui_constants.dart';
import 'package:contacts_manager_app/core/utils/app_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppValidators.validateName', () {
    test('rejects null and blank values', () {
      expect(AppValidators.validateName(null), UiConstants.requiredField);
      expect(AppValidators.validateName('  '), UiConstants.requiredField);
    });

    test('accepts a non-empty name, including surrounding whitespace', () {
      expect(AppValidators.validateName('  Jane Doe  '), isNull);
    });
  });

  group('AppValidators.validateEmail', () {
    test('rejects missing and malformed emails', () {
      expect(AppValidators.validateEmail(''), UiConstants.requiredField);
      expect(AppValidators.validateEmail('jane@'), UiConstants.validEmail);
      expect(AppValidators.validateEmail('jane.example.com'), UiConstants.validEmail);
    });

    test('accepts a valid email', () {
      expect(AppValidators.validateEmail('jane.doe+work@example.co.uk'), isNull);
    });
  });

  group('AppValidators.validatePhone', () {
    test('rejects missing and obviously invalid phone numbers', () {
      expect(AppValidators.validatePhone(null), UiConstants.requiredField);
      expect(AppValidators.validatePhone('123'), UiConstants.validPhone);
      expect(AppValidators.validatePhone('1234567abc'), UiConstants.validPhone);
    });

    test('accepts common international phone formatting', () {
      expect(AppValidators.validatePhone('+20 (100) 123-4567'), isNull);
      expect(AppValidators.validatePhone('020 1234 5678'), isNull);
    });
  });

  group('legacy validators', () {
    test('validates password and confirmation without BuildContext', () {
      expect(AppValidators.validatePassword('abc12345'), isNull);
      expect(AppValidators.validatePassword('short'), UiConstants.validPassword);
      expect(
        AppValidators.validateConfirmPassword('different', 'abc12345'),
        UiConstants.passwordsMismatch,
      );
      expect(AppValidators.validateConfirmPassword('abc12345', 'abc12345'), isNull);
    });

    test('validates usernames without BuildContext', () {
      expect(AppValidators.validateUserName('Jane Doe'), isNull);
      expect(AppValidators.validateUserName('Jane@Doe'), UiConstants.validUserName);
    });
  });
}
