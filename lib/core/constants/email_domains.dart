/// Allowed email provider domains for sign-in / registration.
/// Extend this list as product requirements grow.
abstract final class AllowedEmailDomains {
  static const Set<String> domains = {
    'gmail.com',
    'googlemail.com',
    'icloud.com',
    'me.com',
    'mac.com',
    'outlook.com',
    'hotmail.com',
    'live.com',
    'msn.com',
    'yahoo.com',
    'ymail.com',
    'protonmail.com',
    'proton.me',
    'zoho.com',
  };
}
