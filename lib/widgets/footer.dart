import 'package:flutter/material.dart';

import '../personal_info.dart';
import 'legal_page.dart';

/// Persistent footer shown at the bottom of the page so the legally
/// required Impressum and Datenschutz links stay reachable, each with its
/// own one-click link, from anywhere on the site.
class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 24,
          runSpacing: 8,
          children: [
            Text(
              '© ${DateTime.now().year} ${PersonalInfo.displayName}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
            ),
            _FooterLink(
              label: 'Impressum',
              section: LegalSection.impressum,
            ),
            _FooterLink(
              label: 'Datenschutz',
              section: LegalSection.datenschutz,
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final LegalSection section;

  const _FooterLink({required this.label, required this.section});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LegalPage(initialSection: section)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              decoration: TextDecoration.underline,
            ),
      ),
    );
  }
}
