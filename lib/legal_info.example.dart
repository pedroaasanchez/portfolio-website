// Template for lib/legal_info.dart, which is gitignored so personal data
// used in the Impressum/Datenschutz page never ends up in the public repo.
//
// Copy this file to lib/legal_info.dart and fill in your own details:
//   cp lib/legal_info.example.dart lib/legal_info.dart

class LegalInfo {
  static const String fullName = 'Your Full Legal Name';

  // Must be a real postal address reachable by mail — no PO boxes.
  // A "c/o" line is fine if you have your employer/organization's consent.
  static const List<String> addressLines = [
    'Street and House Number',
    'Postal Code City',
    'Country',
  ];

  static const String phoneDisplay = '+00 000 00000000';
  static String get phoneUri =>
      'tel:${phoneDisplay.replaceAll(RegExp(r'[^0-9+]'), '')}';

  static const String email = 'you@example.com';
  static String get emailUri => 'mailto:$email';

  // The data protection authority responsible for your region, shown in the
  // Datenschutzerklärung's "right to complain" section.
  static const String supervisoryAuthority =
      'Your local data protection supervisory authority';
}
