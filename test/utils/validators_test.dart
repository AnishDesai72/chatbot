import 'package:flutter_test/flutter_test.dart';
import 'package:chatbot/core/utils/validators.dart';

void main() {
  group('validateEmail Tests', () {
    test('should return error when email is null, empty, or whitespace-only', () {
      expect(validateEmail(null), 'Email is required');
      expect(validateEmail(''), 'Email is required');
      expect(validateEmail('   '), 'Email is required');
    });

    test('should return error when email format is invalid', () {
      expect(validateEmail('john'), 'Enter a valid email address');
      expect(validateEmail('john.doe@'), 'Enter a valid email address');
      expect(validateEmail('@domain.com'), 'Enter a valid email address');
      expect(validateEmail('john@domain'), 'Enter a valid email address');
    });

    test('should return null when email format is valid', () {
      expect(validateEmail('john@example.com'), null);
      expect(validateEmail('john.doe+tag@domain.co.uk'), null);
    });
  });

  group('validatePassword Tests', () {
    test('should return error when password is null or empty', () {
      expect(validatePassword(null), 'Password is required');
      expect(validatePassword(''), 'Password is required');
    });

    test('should return error listing all failed requirements', () {
      // 5 chars, lowercase only
      expect(
        validatePassword('abcde'),
        'Password must contain: at least 8 characters, one uppercase letter, one number.',
      );
      // 8 chars, lowercase and numbers only
      expect(
        validatePassword('abcdefg1'),
        'Password must contain: one uppercase letter.',
      );
      // 8 chars, lowercase and uppercase only
      expect(
        validatePassword('Abcdefgh'),
        'Password must contain: one number.',
      );
    });

    test('should return null when password meets all constraints', () {
      expect(validatePassword('ValidPass1'), null);
      expect(validatePassword('aB3defgh'), null);
    });
  });

  group('validateConfirmPassword Tests', () {
    test('should return error when confirm password is null or empty', () {
      expect(validateConfirmPassword('Password123', null), 'Confirm password is required');
      expect(validateConfirmPassword('Password123', ''), 'Confirm password is required');
    });

    test('should return error when passwords do not match', () {
      expect(validateConfirmPassword('Password123', 'Password124'), 'Passwords do not match');
    });

    test('should return null when passwords match exactly', () {
      expect(validateConfirmPassword('Password123', 'Password123'), null);
    });
  });

  group('validateChatMessage Tests', () {
    test('should return error when message is null, empty, or whitespace-only', () {
      expect(validateChatMessage(null), 'Message cannot be empty');
      expect(validateChatMessage(''), 'Message cannot be empty');
      expect(validateChatMessage('   '), 'Message cannot be empty');
    });

    test('should return error when message exceeds 2000 characters limit', () {
      final longMessage = 'a' * 2001;
      expect(validateChatMessage(longMessage), 'Message cannot exceed 2000 characters');
    });

    test('should return null when message is non-empty and under 2000 characters', () {
      expect(validateChatMessage('Hello!'), null);
      expect(validateChatMessage('a' * 2000), null);
    });
  });
}
