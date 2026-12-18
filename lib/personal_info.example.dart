// Template for lib/personal_info.dart, which is gitignored so anything
// identifying you never ends up in the public repo.
//
// Copy this file to lib/personal_info.dart and fill in your own details:
//   cp lib/personal_info.example.dart lib/personal_info.dart

class PersonalInfo {
  static const String displayName = 'Your Name';
  static String get siteTitle => '$displayName — Portfolio';

  static const String githubUrl = 'https://github.com/yourhandle';
  static const String linkedinUrl = 'https://www.linkedin.com/in/yourhandle';

  static const String fullLegalName = 'Your Full Legal Name';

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

  // Link to your CV PDF, shown as "Download CV" in the Get in touch section.
  // Leave empty to hide the button.
  static const String cvUrl = '';

  // The data protection authority responsible for your region, shown in the
  // Datenschutzerklärung's "right to complain" section.
  static const String supervisoryAuthority =
      'Your local data protection supervisory authority';

  // Shown in the "About Me" section. Paragraphs separated by blank lines.
  static const String aboutMeBio =
      'Write a short bio about yourself here.\n\n'
      'You can use multiple paragraphs, like this one.';
}
