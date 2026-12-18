import 'package:flutter/material.dart';
import '../personal_info.dart';
import '../site_config.dart';
import 'social_media_icons.dart';

class HeroHeader extends StatelessWidget {
  final bool isMobile;
  const HeroHeader({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return isMobile ? _buildMobileLayout(context) : _buildDesktopLayout(context);
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildPortraitImage(context, 180.0),
          const SizedBox(height: 32),
          _buildInfoColumn(context, isMobile: true),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < SiteConfig.compactBreakpoint;
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 48 : 80, vertical: compact ? 80 : 100),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildPortraitImage(context, compact ? 200.0 : 260.0),
          SizedBox(width: compact ? 40 : 72),
          Flexible(child: _buildInfoColumn(context, isMobile: false)),
        ],
      ),
    );
  }

  Widget _buildPortraitImage(BuildContext context, double size) {
    final primary = Theme.of(context).colorScheme.primary;
    // Offset amber border frame — sharp, modern alternative to a circle crop.
    return SizedBox(
      width: size + 12,
      height: size + 12,
      child: Stack(
        children: [
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: size,
              height: size,
              color: primary.withValues(alpha: 0.25),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: SizedBox(
              width: size,
              height: size,
              child: Image.asset(
                'assets/images/portrait.jpg',
                fit: BoxFit.cover,
                // The portrait is gitignored, so it can be missing locally.
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(BuildContext context, {required bool isMobile}) {
    final colorScheme = Theme.of(context).colorScheme;
    final crossAxis =
        isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = isMobile ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: crossAxis,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          PersonalInfo.displayName,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
          textAlign: textAlign,
        ),
        const SizedBox(height: 12),
        Container(
          width: 48,
          height: 3,
          color: colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Computer Science Graduate & Software Developer',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.65),
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
          textAlign: textAlign,
        ),
        SizedBox(height: isMobile ? 32 : 0),
        if (isMobile) const SocialMediaIcons(),
      ],
    );
  }
}
