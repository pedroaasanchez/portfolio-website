import 'package:flutter/material.dart';
import 'social_media_icons.dart';

class HeroHeader extends StatelessWidget {
  final bool isMobile;
  const HeroHeader({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // We still use LayoutBuilder here to adjust text sizes and padding,
        // but the main mobile/desktop switch is now in main.dart.
        if (isMobile) {
          return _buildMobileLayout(context);
        } else {
          return _buildDesktopLayout(context);
        }
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildPortraitImage(200.0),
          const SizedBox(height: 24),
          _buildInfoColumn(context, isMobile: true),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 50),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildPortraitImage(250.0),
          const SizedBox(width: 50),
          Flexible(
            child: _buildInfoColumn(context, isMobile: false),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitImage(double size) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.asset(
        'assets/images/pedro-portrait-bw.jpg',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildInfoColumn(BuildContext context, {required bool isMobile}) {
    final crossAxisAlignment =
        isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = isMobile ? TextAlign.center : TextAlign.start;

    final nameStyle = isMobile
        ? Theme.of(context)
            .textTheme
            .displaySmall
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context)
            .textTheme
            .displayLarge
            ?.copyWith(fontWeight: FontWeight.bold);

    final titleStyle = isMobile
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.titleLarge;

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Pedro Sanchez',
          style: nameStyle,
          textAlign: textAlign,
        ),
        SizedBox(height: isMobile ? 12 : 20),
        Text(
          'Applied Computer Science Graduate & Software Developer',
          style: titleStyle,
          textAlign: textAlign,
        ),
        SizedBox(height: isMobile ? 24 : 30),
        if (isMobile) const SocialMediaIcons(),
      ],
    );
  }
}

