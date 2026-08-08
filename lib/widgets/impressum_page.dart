import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Legal notice required for websites established in Germany under § 5 DDG
/// (Digitale-Dienste-Gesetz).
class ImpressumPage extends StatelessWidget {
  const ImpressumPage({super.key});

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Impressum'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Impressum',
                  style: textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Legal Notice — Angaben gemäß § 5 DDG',
                  style: textTheme.titleMedium,
                ),
                const Divider(height: 40),
                _buildSectionHeader(context, 'Angaben gemäß § 5 DDG'),
                const SizedBox(height: 12),
                const _InfoLine('Your Full Legal Name'),
                const _InfoLine('c/o Organization'),
                const _InfoLine('Street and House Number'),
                const _InfoLine('Postal Code City'),
                const _InfoLine('Germany'),
                const SizedBox(height: 32),
                _buildSectionHeader(context, 'Kontakt'),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => _launchURL('tel:+0000000000'),
                  child: const _InfoLine('Telefon: +00 000 00000000'),
                ),
                InkWell(
                  onTap: () => _launchURL('mailto:you@example.com'),
                  child: const _InfoLine('E-Mail: you@example.com'),
                ),
                const SizedBox(height: 32),
                _buildSectionHeader(context, 'Haftungsausschluss'),
                const SizedBox(height: 12),
                Text(
                  'Haftung für Inhalte',
                  style: textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Die Inhalte dieser Seite wurden mit größtmöglicher Sorgfalt erstellt. Für die Richtigkeit, Vollständigkeit und Aktualität der Inhalte kann jedoch keine Gewähr übernommen werden. Als Diensteanbieter bin ich gemäß § 7 Abs. 1 DDG für eigene Inhalte auf diesen Seiten nach den allgemeinen Gesetzen verantwortlich. Nach §§ 8 bis 10 DDG bin ich als Diensteanbieter jedoch nicht verpflichtet, übermittelte oder gespeicherte fremde Informationen zu überwachen oder nach Umständen zu forschen, die auf eine rechtswidrige Tätigkeit hinweisen.',
                  style: textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
                const SizedBox(height: 20),
                Text(
                  'Haftung für Links',
                  style: textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Diese Seite enthält Links zu externen Websites Dritter, auf deren Inhalte kein Einfluss besteht. Deshalb kann für diese fremden Inhalte auch keine Gewähr übernommen werden. Für die Inhalte der verlinkten Seiten ist stets der jeweilige Anbieter oder Betreiber der Seiten verantwortlich.',
                  style: textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
                const SizedBox(height: 20),
                Text(
                  'Urheberrecht',
                  style: textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Die durch den Seitenbetreiber erstellten Inhalte und Werke auf dieser Seite unterliegen dem deutschen Urheberrecht. Beiträge Dritter sind als solche gekennzeichnet.',
                  style: textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleLarge
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String text;

  const _InfoLine(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
