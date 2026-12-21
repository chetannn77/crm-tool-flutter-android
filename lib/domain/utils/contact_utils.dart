import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/crm_models.dart';
import '../models/deal_stage.dart';
import 'money_format.dart';

class SyncTableException implements Exception {
  const SyncTableException(this.table, this.cause);
  final String table;
  final Object cause;

  @override
  String toString() => '[$table] $cause';
}

class ContactUtils {
  ContactUtils._();

  static String normalizePhone(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (!RegExp(r'^\+?[\d()\s.\-]+$').hasMatch(trimmed)) return '';

    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (trimmed.startsWith('+')) {
      if (RegExp(r'^91[1-9]\d{9}$').hasMatch(digits)) {
        return '+$digits';
      }
      if (digits.length >= 8 &&
          digits.length <= 15 &&
          !digits.startsWith('91')) {
        return '+$digits';
      }
      return '';
    }
    if (RegExp(r'^0091[1-9]\d{9}$').hasMatch(digits)) {
      return '+${digits.substring(2)}';
    }
    if (RegExp(r'^91[1-9]\d{9}$').hasMatch(digits)) {
      return '+$digits';
    }
    if (RegExp(r'^0[1-9]\d{9}$').hasMatch(digits)) {
      return '+91${digits.substring(1)}';
    }
    if (RegExp(r'^[1-9]\d{9}$').hasMatch(digits)) {
      return '+91$digits';
    }
    return '';
  }

  static Uri? buildCallUri(String phone) {
    final normalized = normalizePhone(phone);
    if (normalized.isEmpty) return null;
    return Uri(scheme: 'tel', path: normalized);
  }

  static String stageWhatsAppMessage({
    required ClientModel client,
    DealModel? deal,
    required String companyName,
  }) {
    final brand = companyName.trim();
    final fromBrand = brand.isEmpty ? '' : ' from $brand';
    final withBrand = brand.isEmpty ? '' : ' with $brand';
    final name = client.name.trim().isEmpty ? 'there' : client.name.trim();

    if (deal == null) {
      return 'Hello $name, following up$fromBrand regarding your inquiry. Please let us know a convenient time to speak. Thank you.';
    }

    final title = deal.workTitle.trim();
    switch (deal.stage) {
      case DealStage.newInquiry:
        return 'Hello $name, thank you for contacting${brand.isEmpty ? ' us' : ' $brand'} regarding $title. Please share a convenient time for a brief call or site visit. Thank you.';
      case DealStage.siteVisitedRfq:
        return 'Hello $name, following up$fromBrand on the site review and requirements for $title. Please let us know if there are any additions so we can proceed. Thank you.';
      case DealStage.quotationSent:
        final quoted = deal.effectiveAmountPaise > 0
            ? ' of ${MoneyFormat.formatInr(deal.effectiveAmountPaise)}'
            : '';
        return 'Hello $name, we are following up$fromBrand on the quotation$quoted shared for $title. Kindly let us know if you need any clarifications. Thank you.';
      case DealStage.confirmedWorking:
        if (deal.pendingPaise > 0) {
          return 'Hello $name, regarding your confirmed $title project$withBrand: a balance of ${MoneyFormat.formatInr(deal.pendingPaise)} is currently pending. Kindly update us once processed. Thank you.';
        }
        return 'Hello $name, sharing a quick update$fromBrand on your $title work. Please reach out if you need anything. Thank you.';
      case DealStage.completed:
        return 'Hello $name, thank you for choosing${brand.isEmpty ? ' us' : ' $brand'} for $title. Everything is completed and settled. We truly appreciate your business.';
      case DealStage.lost:
        return 'Hello $name, thank you for considering${brand.isEmpty ? ' us' : ' $brand'} for $title. Feel free to reach out anytime for future requirements.';
    }
  }

  static Map<String, String> stageMessageTemplates({
    required ClientModel client,
    required DealModel deal,
    required String companyName,
  }) {
    final brand = companyName.trim();
    final fromBrand = brand.isEmpty ? '' : ' from $brand';
    final name = client.name.trim().isEmpty ? 'there' : client.name.trim();
    final title = deal.workTitle.trim();
    return {
      'Initial Follow-Up':
          'Hello $name, thank you for reaching out${brand.isEmpty ? '' : ' to $brand'} regarding $title. Please share a convenient time to connect. Thank you.',
      'Site Visit & RFQ':
          'Hello $name, following up$fromBrand regarding the site visit and requirement details for $title. Thank you.',
      'Quotation Follow-Up':
          'Hello $name, following up$fromBrand on our quotation${deal.effectiveAmountPaise > 0 ? ' (${MoneyFormat.formatInr(deal.effectiveAmountPaise)})' : ''} for $title. Please let us know how you would like to proceed.',
      'Payment Reminder':
          'Hello $name, polite reminder$fromBrand that a balance of ${MoneyFormat.formatInr(deal.pendingPaise)} is due for $title. Kindly update once transferred. Thank you.',
      'Completion Thank-You':
          'Hello $name, thank you for trusting${brand.isEmpty ? ' us' : ' $brand'} with $title. We appreciate your business.',
    };
  }

  static Uri? buildWhatsAppUri({
    required String phone,
    required String message,
  }) {
    final normalized = normalizePhone(phone);
    if (normalized.isEmpty) return null;
    final digits = normalized.replaceAll(RegExp(r'\D'), '');
    return Uri.https('wa.me', '/$digits', {'text': message});
  }

  static String? secureHttpsUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty ||
        trimmed.length > 2048 ||
        RegExp(r'\s').hasMatch(trimmed)) {
      return null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri.toString();
  }

  static String friendlyError(Object error) {
    if (error is FormatException) return error.message;

    if (error is AuthException) {
      final msg = error.message;
      final lower = msg.toLowerCase();
      if (lower.contains('invalid login credentials') ||
          lower.contains('invalid_credentials')) {
        return 'Incorrect email or password. Please check your details and try again.';
      }
      if (lower.contains('email not confirmed')) {
        return 'Please confirm your email address from your inbox before signing in.';
      }
      if (lower.contains('user already registered') ||
          lower.contains('already been registered')) {
        return 'An account with this email already exists. Sign in instead.';
      }
      if (lower.contains('rate limit') ||
          lower.contains('too many requests') ||
          error.statusCode == '429') {
        return 'Too many attempts right now. Please wait a minute and try again.';
      }
      if (lower.contains('password should be at least') ||
          lower.contains('weak_password')) {
        return 'Choose a stronger password with at least 8 characters.';
      }
      if (error.statusCode == '401' ||
          error.code == 'session_expired' ||
          error.code == 'session_not_found' ||
          error.code == 'refresh_token_not_found' ||
          lower.contains('jwt expired') ||
          lower.contains('refresh token') ||
          lower.contains('session')) {
        return 'Session expired or invalid. Please sign in again.';
      }
      return msg;
    }

    if (error is PostgrestException) {
      final code = (error.code ?? '').trim();
      final lower = error.message.toLowerCase();
      if (code == '401' ||
          code == 'PGRST301' ||
          code == 'PGRST302' ||
          code == 'PGRST303' ||
          lower.contains('jwt expired') ||
          lower.contains('invalid jwt')) {
        return 'Session expired or invalid. Please sign in again.';
      }
      if (code == '23505' || lower.contains('duplicate key')) {
        return 'This phone number or receipt already exists in your workspace.';
      }
      if (code == '23514') {
        return 'A field value violates a workspace rule: ${error.message}';
      }
      if (code == '42501' ||
          code == '403' ||
          lower.contains('permission denied') ||
          lower.contains('row-level security')) {
        return 'Database permission denied (${code.isEmpty ? '42501' : code}): ${error.message}';
      }
      if (code == '42P01' ||
          code == 'PGRST205' ||
          code == '42703' ||
          code == 'PGRST204') {
        return 'Database schema mismatch ($code): ${error.message}';
      }
      return code.isEmpty ? error.message : '${error.message} ($code)';
    }

    if (error is SyncTableException) {
      final causeMsg = friendlyError(error.cause);
      if (causeMsg.startsWith('Session expired')) return causeMsg;
      return 'Sync failed on ${error.table}: $causeMsg';
    }

    final msg = error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '');
    final lower = msg.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Incorrect email or password. Please check your details and try again.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please confirm your email address from your inbox before signing in.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('already been registered')) {
      return 'An account with this email already exists. Sign in instead.';
    }
    if (lower.contains('rate limit') ||
        lower.contains('too many requests') ||
        lower.contains('429')) {
      return 'Too many attempts right now. Please wait a minute and try again.';
    }
    if (lower.contains('password should be at least') ||
        lower.contains('weak_password')) {
      return 'Choose a stronger password with at least 8 characters.';
    }
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('clientexception') ||
        lower.contains('connection') ||
        lower.contains('timed out')) {
      return 'No internet connection right now. Changes stay saved on your device.';
    }
    if (lower.contains('jwt expired') ||
        lower.contains('refresh_token_not_found') ||
        lower.contains('invalid refresh token') ||
        lower.contains('session_not_found') ||
        lower.contains('invalid jwt') ||
        lower.contains('pgrst301') ||
        lower.contains('pgrst302') ||
        lower.contains('statuscode: 401')) {
      return 'Session expired or invalid. Please sign in again.';
    }
    if (lower.contains('23505') || lower.contains('duplicate key')) {
      return 'This phone number or receipt already exists in your workspace.';
    }
    if (lower.contains('42501') || lower.contains('permission denied')) {
      return 'Database permission denied (42501): $msg';
    }
    return msg;
  }
}
