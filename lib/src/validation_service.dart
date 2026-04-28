import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final validationServiceProvider = Provider<ValidationService>((ref) {
  return ValidationService();
});

/// Service for validating text fields.
class ValidationService {
  /// Validate that the [value] is not empty.
  bool notEmptyValidator(String? value) {
    return value?.trim().isNotEmpty ?? false;
  }

  bool emailValidator(String? value) {
    return EmailValidator.validate(value ?? '');
  }

  bool passwordValidator(String? password) {
    return password?.isNotEmpty ?? false;
  }

  bool nameValidator(String? name) {
    return name?.trim().isNotEmpty ?? false;
  }

  bool phoneValidator(String? phone) {
    // Empty phone numbers are allowed.
    if (phone?.isEmpty ?? true) {
      return true;
    }

    // A simple regex that matches any phone number that contains reasonable
    // characters and has a reasonable length.
    return RegExp(r'^\s?\+?[0-9 \-\(\)\.]{6,32}\s?$').hasMatch(phone!);
  }

  /// Match a url that can be opened in a browser.
  ///
  /// That means it must not start with http:// or https://.
  bool urlValidator(
    String? url, {
    bool allowEmpty = false,
    bool requireProtocol = false,
  }) {
    final cleanedUrl = url?.trim() ?? '';

    if (allowEmpty && cleanedUrl.isEmpty) {
      return true;
    }

    if (requireProtocol) {
      return RegExp(r'^(?:https?:\/\/)[A-Za-z0-9_-]+\.+[A-Za-z0-9.\/%&=\?_:;-]+$').hasMatch(cleanedUrl);
    }
    return RegExp(r'^(?:https?:\/\/)?[A-Za-z0-9_-]+\.+[A-Za-z0-9.\/%&=\?_:;-]+$').hasMatch(cleanedUrl);
  }

  /// Validate an organization number.
  ///
  /// The validator expects a string of 10 digits. Spaces and dashes are ignored.
  ///
  /// If the number matches the above, as well as the Luhn algorithm, `true` is
  /// returned.
  bool orgNumberValidator(String? orgNumber) {
    if (orgNumber == null) {
      return false;
    }

    final digits = orgNumber.replaceAll(RegExp(r'[- ]'), '');

    if (digits.length != 10) {
      return false;
    }

    final checkDigit = int.parse(digits[9]);

    var sum = 0;
    for (var i = 0; i < 9; i++) {
      final digit = int.parse(digits[i]);

      final weight = digit * (2 - (i % 2));

      sum += (weight ~/ 10) + (weight % 10);
    }

    final calculatedCheckDigit = (10 - (sum % 10)) % 10;

    return checkDigit == calculatedCheckDigit;
  }

  /// Validate an integer.
  bool numberValidator(String? value) {
    if (value == null) return false;

    return int.tryParse(value) != null;
  }

  /// Run `validate` function on [formKey].
  ///
  /// Throws an exception if the key is not in the widget tree.
  bool validate(GlobalKey<FormState> formKey) {
    return formKey.currentState!.validate();
  }
}
