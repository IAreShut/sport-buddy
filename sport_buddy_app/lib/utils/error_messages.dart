import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/sport_repository.dart';

/// Converts technical auth, database, storage, and network errors into
/// short, plain-English messages suitable for end users.
String formatUserError(
  Object error, {
  String fallback = 'Something went wrong. Please try again.',
}) {
  if (error is EmailConfirmationRequiredException) {
    return error.toString();
  }

  if (error is AuthException) {
    return _formatAuthError(error);
  }

  if (error is PostgrestException) {
    return _formatPostgrestError(error);
  }

  if (error is StorageException) {
    return 'Could not upload the photo right now. Please try a smaller JPG or PNG and try again.';
  }

  final raw = error.toString().trim();
  final lower = raw.toLowerCase();

  if (lower.contains('socketexception') ||
      lower.contains('timeoutexception') ||
      lower.contains('failed to fetch') ||
      lower.contains('xmlhttprequest') ||
      lower.contains('connection refused') ||
      lower.contains('network')) {
    return 'Connection error. Please check your internet connection and try again.';
  }

  // Pass through intentional plain-English exceptions thrown by our repositories.
  if (error is Exception && raw.startsWith('Exception: ')) {
    final message = raw.substring('Exception: '.length).trim();
    final lowerMsg = message.toLowerCase();
    final looksTechnical =
        message.isEmpty ||
        lowerMsg.contains('postgrest') ||
        lowerMsg.contains('authapi') ||
        lowerMsg.contains('authexception') ||
        lowerMsg.contains('storageexception') ||
        lowerMsg.contains('stack') ||
        lowerMsg.contains('http://') ||
        lowerMsg.contains('https://');
    if (!looksTechnical) {
      return message;
    }
  }

  return fallback;
}

String _formatAuthError(AuthException error) {
  final code = (error.code ?? '').toLowerCase();
  final status = (error.statusCode ?? '').trim();
  final message = error.message.toLowerCase();

  if (code == 'over_email_send_rate_limit' ||
      status == '429' ||
      message.contains('rate limit')) {
    return 'Too many email requests right now. Please wait a bit before trying again, or ask an admin to check email confirmation settings.';
  }

  if (code == 'invalid_credentials' ||
      message.contains('invalid login credentials')) {
    return 'Incorrect email or password. Please try again.';
  }

  if (code == 'email_not_confirmed' ||
      message.contains('email not confirmed')) {
    return 'Please confirm your email address first before signing in.';
  }

  if (code == 'user_already_exists' ||
      message.contains('already registered') ||
      message.contains('already exists')) {
    return 'An account with this email already exists. Try signing in instead.';
  }

  if (code == 'weak_password' || message.contains('password should be')) {
    return 'Password is too weak. Use at least 6 characters.';
  }

  if (code == 'invalid_email' ||
      message.contains('unable to validate email')) {
    return 'Please enter a valid email address.';
  }

  if (code == 'signup_disabled' || message.contains('signups not allowed')) {
    return 'New account registration is currently disabled. Please contact an admin.';
  }

  return 'Could not complete sign in right now. Please try again.';
}

String _formatPostgrestError(PostgrestException error) {
  switch (error.code) {
    case '42501':
      return 'You do not have permission to perform this action.';
    case '23505':
      return 'This record already exists.';
    case '22P02':
      return 'Invalid input value. Please check your details and try again.';
    default:
      return 'Could not save or load data right now. Please try again.';
  }
}
