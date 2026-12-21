import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../content.dart';

/// "Get in touch" section: email, LinkedIn and, when [SiteContent.cvUrl]
/// is set, a CV download.
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  static Future<void> _open(String url) async {
    if (!await launchUrl(Uri.parse(url))) debugPrint('Could not launch $url');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: colorScheme.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 80),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Get in touch',
                style: textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(width: 48, height: 3, color: colorScheme.primary),
              const SizedBox(height: 32),
              Text(
                SiteContent.contactIntro,
                style: textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.7),
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  FilledButton.icon(
                    onPressed: () => _open(SiteContent.emailUri),
                    icon: const FaIcon(FontAwesomeIcons.envelope, size: 16),
                    label: Text(SiteContent.email),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _open(SiteContent.linkedinUrl),
                    icon: const FaIcon(FontAwesomeIcons.linkedin, size: 16),
                    label: const Text('LinkedIn'),
                  ),
                  if (SiteContent.cvUrl.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: () => _open(SiteContent.cvUrl),
                      icon: const FaIcon(FontAwesomeIcons.filePdf, size: 16),
                      label: const Text('Download CV (PDF)'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
