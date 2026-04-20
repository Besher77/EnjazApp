import 'package:enjaz_app/core/constants/email_domains.dart';

/// Form validators shared across auth and settings flows.
abstract final class AppValidators {
  static String? required(String? v, String messageKey) {
    if (v == null || v.trim().isEmpty) return messageKey;
    return null;
  }

  static String? email(String? value, String emptyMsg, String invalidMsg) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return emptyMsg;
    final at = v.indexOf('@');
    if (at <= 0 || at == v.length - 1) return invalidMsg;
    final domain = v.substring(at + 1).toLowerCase();
    if (!AllowedEmailDomains.domains.contains(domain)) return invalidMsg;
    final local = v.substring(0, at);
    if (local.isEmpty) return invalidMsg;
    // Lightweight RFC-ish check without over-engineering.
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(v)) return invalidMsg;
    return null;
  }

  static String? password(String? value, String emptyMsg, String shortMsg) {
    final v = value ?? '';
    if (v.isEmpty) return emptyMsg;
    if (v.length < 8) return shortMsg;
    return null;
  }
}
