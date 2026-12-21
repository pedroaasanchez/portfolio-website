import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../content.dart';

/// A reusable widget that displays a row of social media icons.
class SocialMediaIcons extends StatelessWidget {
  const SocialMediaIcons({super.key});

  // Helper method to create a reusable icon button.
  Widget _buildIcon(FaIconData icon, String url) {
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
        _buildIcon(FontAwesomeIcons.github, SiteContent.githubUrl),
        _buildIcon(FontAwesomeIcons.linkedin, SiteContent.linkedinUrl),
        _buildIcon(FontAwesomeIcons.envelope, SiteContent.emailUri),
        if (SiteContent.phoneDisplay.isNotEmpty)
          _buildIcon(FontAwesomeIcons.phone, SiteContent.phoneUri),
      ],
    );
  }
}
