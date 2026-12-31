import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sport_buddy_app/data/sport_repository.dart';
import 'package:sport_buddy_app/utils/error_messages.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('maps over_email_send_rate_limit to friendly message', () {
    const error = AuthException(
      'email rate limit exceeded',
      code: 'over_email_send_rate_limit',
      statusCode: '429',
    );
    final result = formatUserError(error);
    expect(result, contains('Too many email requests'));
    expect(result, isNot(contains('AuthException')));
  });

  test('maps common auth exceptions to friendly copy', () {
    expect(
      formatUserError(
        const AuthException(
          'Invalid login credentials',
          code: 'invalid_credentials',
        ),
      ),
      'Incorrect email or password. Please try again.',
    );
    expect(
      formatUserError(
        const AuthException('Email not confirmed', code: 'email_not_confirmed'),
      ),
      'Please confirm your email address first before signing in.',
    );
    expect(
      formatUserError(
        const AuthException('User already registered', code: 'user_already_exists'),
      ),
      'An account with this email already exists. Try signing in instead.',
    );
    expect(
      formatUserError(
        const AuthException('Password should be at least 6 characters', code: 'weak_password'),
      ),
      'Password is too weak. Use at least 6 characters.',
    );
    expect(
      formatUserError(const AuthException('Unexpected internal failure')),
      'Could not complete sign in right now. Please try again.',
    );
  });

  test('maps PostgrestException and StorageException without technical details', () {
    final denied = formatUserError(
      const PostgrestException(message: 'permission denied for table activities', code: '42501'),
    );
    expect(denied, 'You do not have permission to perform this action.');
    expect(denied, isNot(contains('activities')));

    final genericDb = formatUserError(
      const PostgrestException(message: 'relation public.foo missing', code: '42P01'),
    );
    expect(genericDb, 'Could not save or load data right now. Please try again.');

    final storage = formatUserError(const StorageException('Bucket error'));
    expect(storage, contains('Could not upload the photo'));
  });

  test('maps network and timeout errors to friendly connection message', () {
    expect(
      formatUserError(TimeoutException('timed out')),
      'Connection error. Please check your internet connection and try again.',
    );
    expect(
      formatUserError(Exception('ClientException: Failed to fetch')),
      'Connection error. Please check your internet connection and try again.',
    );
  });

  test('preserves EmailConfirmationRequiredException and hides raw technical errors', () {
    const confirm = EmailConfirmationRequiredException('aiman@uitm.edu.my');
    expect(formatUserError(confirm), confirm.toString());

    expect(
      formatUserError(Exception('Your account is currently suspended.')),
      'Your account is currently suspended.',
    );
    expect(
      formatUserError(Exception('PostgrestException: internal stack trace')),
      'Something went wrong. Please try again.',
    );
    expect(
      formatUserError(StateError('bad state')),
      'Something went wrong. Please try again.',
    );
  });
}
