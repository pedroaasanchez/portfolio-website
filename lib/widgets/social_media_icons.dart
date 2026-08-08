import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../legal_info.dart';
import '../site_config.dart';

/// A reusable widget that displays a row of social media icons.
class SocialMediaIcons extends StatelessWidget {
  const SocialMediaIcons({super.key});

  // Helper method to create a reusable icon button.
  Widget _buildIcon(IconData icon, String url) {
    return IconButton(
      icon: FaIcon(icon),
      iconSize: 28.0,
      splashRadius: 28.0,
      onPressed: () async {
        final Uri uri = Uri.parse(url);
        if (!await launchUrl(uri)) {
          debugPrint('Could not launch $uri');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrap allows the icons to wrap to the next line on very small screens.
    return Wrap(
      spacing: 16.0,
      runSpacing: 16.0,
      alignment: WrapAlignment.center,
      children: [
        _buildIcon(FontAwesomeIcons.github, SiteConfig.githubUrl),
        _buildIcon(FontAwesomeIcons.linkedin, SiteConfig.linkedinUrl),
        _buildIcon(FontAwesomeIcons.envelope, LegalInfo.emailUri),
        _buildIcon(FontAwesomeIcons.phone, LegalInfo.phoneUri),
      ],
    );
  }
}
