// Uses flutter_test, available through the existing flutter_test dev dependency.
// No mockito/mocktail dev dependency is required: Validators is pure Dart.

import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/utils/validators.dart';

void main() {
  group('Validators.required', () {
    test('rejects null, empty and whitespace-only values', () {
      expect(Validators.required(null, 'Email'), 'Email is required');
      expect(Validators.required('', 'Email'), 'Email is required');
      expect(Validators.required('   ', 'Email'), 'Email is required');
    });

    test('accepts a non-empty value', () {
      expect(Validators.required('hello', 'Email'), isNull);
    });
  });

  group('Validators.email', () {
    test('rejects missing and malformed addresses', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email('  '), 'Email is required');
      expect(Validators.email('not-an-email'), 'Enter a valid email address');
      expect(Validators.email('user@domain'), 'Enter a valid email address');
    });

    test('accepts valid addresses and trims surrounding whitespace', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('  user@example.co  '), isNull);
    });
  });

  group('Validators.password', () {
    test('rejects missing and short passwords', () {
      expect(Validators.password(null), 'Password is required');
      expect(Validators.password(''), 'Password is required');
      expect(
        Validators.password('1234567'),
        'Password must be at least 8 characters',
      );
    });

    test('accepts passwords of at least eight characters', () {
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('correct horse battery'), isNull);
    });
  });

  group('Validators.phone', () {
    test('rejects missing, malformed and too-short numbers', () {
      expect(Validators.phone(null), 'Phone is required');
      expect(Validators.phone(' '), 'Phone is required');
      expect(Validators.phone('abc'), 'Enter a valid phone number');
      expect(Validators.phone('12345'), 'Enter a valid phone number');
    });

    test('accepts common international and formatted numbers', () {
      expect(Validators.phone('+1 (555) 123-4567'), isNull);
      expect(Validators.phone(' 07700900123 '), isNull);
    });
  });

  group('Validators.name', () {
    test('rejects missing and overlong names', () {
      expect(Validators.name(null), 'Full name is required');
      expect(Validators.name('  '), 'Full name is required');
      expect(Validators.name('a' * 121), 'Full name is too long');
    });

    test('accepts names up to 120 characters', () {
      expect(Validators.name('Ada Lovelace'), isNull);
      expect(Validators.name('a' * 120), isNull);
    });
  });

  group('Validators.normalizeEmail', () {
    test('trims and lowercases addresses before a backend call', () {
      expect(
        Validators.normalizeEmail('  Rider@VELORA.COM  '),
        'rider@velora.com',
      );
      expect(Validators.normalizeEmail('rider@velora.com'), 'rider@velora.com');
    });
  });

  group('Validators.passwordStrength', () {
    test('scores empty, short, fair, good and strong passwords', () {
      expect(Validators.passwordStrength(null), 0);
      expect(Validators.passwordStrength(''), 0);
      expect(Validators.passwordStrength('short'), 1);
      expect(Validators.passwordStrength('12345678'), 2);
      expect(Validators.passwordStrength('Rider123'), 3);
      expect(Validators.passwordStrength('Rider@123456'), 4);
    });
  });
}
