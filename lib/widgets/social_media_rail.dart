import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../personal_info.dart';

/// A custom widget for the static side rail containing social media icons.
class SocialMediaRail extends StatelessWidget {
  const SocialMediaRail({super.key});

  // Helper method to create a reusable icon button for the rail.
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
    return Container(
      width: 80, // Fixed width for the rail
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        // MainAxisAlignment.center centers the icons vertically.
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildIcon(FontAwesomeIcons.github, PersonalInfo.githubUrl),
          const SizedBox(height: 20),
          _buildIcon(FontAwesomeIcons.linkedin, PersonalInfo.linkedinUrl),
          const SizedBox(height: 20),
          _buildIcon(FontAwesomeIcons.envelope, PersonalInfo.emailUri),
          const SizedBox(height: 20),
          _buildIcon(FontAwesomeIcons.phone, PersonalInfo.phoneUri),
        ],
      ),
    );
  }
}
