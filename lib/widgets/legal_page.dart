import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../content.dart';

/// Which section of the combined legal page to scroll to on open.
enum LegalSection { impressum, datenschutz }

/// Combined Impressum (§ 5 DDG) and Datenschutzerklärung (Art. 13 DSGVO)
/// page. German law allows both duties to live on one page as long as each
/// is clearly labeled and reachable with its own one-click link — see the
/// two footer links that open this page at [initialSection].
///
/// Personal data comes from [SiteContent], i.e. content/content.yaml, which
/// is gitignored — see content.example.yaml for the format.
class LegalPage extends StatefulWidget {
  final LegalSection initialSection;

  const LegalPage({super.key, this.initialSection = LegalSection.impressum});

  @override
  State<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<LegalPage> {
  final GlobalKey _impressumKey = GlobalKey();
  final GlobalKey _datenschutzKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.initialSection == LegalSection.datenschutz) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _datenschutzKey.currentContext;
        if (context != null) {
          Scrollable.ensureVisible(context,
              duration: const Duration(milliseconds: 300));
        }
      });
    }
  }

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
        title: const Text('Impressum & Datenschutz'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  key: _impressumKey,
                  child: _buildImpressum(context, textTheme),
                ),
                const SizedBox(height: 56),
                const Divider(),
                const SizedBox(height: 56),
                Container(
                  key: _datenschutzKey,
                  child: _buildDatenschutz(context, textTheme),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImpressum(BuildContext context, TextTheme textTheme) {
    final addressLines =
        SiteContent.addressLines.where((l) => l.trim().isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Impressum',
          style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text('Legal Notice — Angaben gemäß § 5 DDG',
            style: textTheme.titleMedium),
        const Divider(height: 40),
        _buildSectionHeader(context, 'Angaben gemäß § 5 DDG'),
        const SizedBox(height: 12),
        _InfoLine(SiteContent.fullLegalName),
        ...addressLines.map((l) => _InfoLine(l)),
        const SizedBox(height: 32),
        _buildSectionHeader(context, 'Kontakt'),
        const SizedBox(height: 12),
        if (SiteContent.phoneDisplay.isNotEmpty)
          InkWell(
            onTap: () => _launchURL(SiteContent.phoneUri),
            child: _InfoLine('Telefon: ${SiteContent.phoneDisplay}'),
          ),
        InkWell(
          onTap: () => _launchURL(SiteContent.emailUri),
          child: _InfoLine('E-Mail: ${SiteContent.email}'),
        ),
        const SizedBox(height: 32),
        _buildSectionHeader(context, 'Haftungsausschluss'),
        const SizedBox(height: 12),
        _buildSubHeading(textTheme, 'Haftung für Inhalte'),
        const SizedBox(height: 8),
        _buildParagraph(
          textTheme,
          'Die Inhalte dieser Seite wurden mit größtmöglicher Sorgfalt erstellt. Für die Richtigkeit, Vollständigkeit und Aktualität der Inhalte kann jedoch keine Gewähr übernommen werden. Als Diensteanbieter bin ich gemäß § 7 Abs. 1 DDG für eigene Inhalte auf diesen Seiten nach den allgemeinen Gesetzen verantwortlich. Nach §§ 8 bis 10 DDG bin ich als Diensteanbieter jedoch nicht verpflichtet, übermittelte oder gespeicherte fremde Informationen zu überwachen oder nach Umständen zu forschen, die auf eine rechtswidrige Tätigkeit hinweisen.',
        ),
        const SizedBox(height: 20),
        _buildSubHeading(textTheme, 'Haftung für Links'),
        const SizedBox(height: 8),
        _buildParagraph(
          textTheme,
          'Diese Seite enthält Links zu externen Websites Dritter, auf deren Inhalte kein Einfluss besteht. Deshalb kann für diese fremden Inhalte auch keine Gewähr übernommen werden. Für die Inhalte der verlinkten Seiten ist stets der jeweilige Anbieter oder Betreiber der Seiten verantwortlich.',
        ),
        const SizedBox(height: 20),
        _buildSubHeading(textTheme, 'Urheberrecht'),
        const SizedBox(height: 8),
        _buildParagraph(
          textTheme,
          'Die durch den Seitenbetreiber erstellten Inhalte und Werke auf dieser Seite unterliegen dem deutschen Urheberrecht. Beiträge Dritter sind als solche gekennzeichnet.',
        ),
      ],
    );
  }

  Widget _buildDatenschutz(BuildContext context, TextTheme textTheme) {
    final addressLines =
        SiteContent.addressLines.where((l) => l.trim().isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Datenschutzerklärung',
          style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text('Privacy Notice — Angaben gemäß Art. 13 DSGVO',
            style: textTheme.titleMedium),
        const Divider(height: 40),
        _buildSectionHeader(context, '1. Verantwortlicher'),
        const SizedBox(height: 12),
        _InfoLine(SiteContent.fullLegalName),
        _InfoLine(addressLines),
        InkWell(
          onTap: () => _launchURL(SiteContent.emailUri),
          child: _InfoLine('E-Mail: ${SiteContent.email}'),
        ),
        const SizedBox(height: 32),
        _buildSectionHeader(context, '2. Hosting & Bereitstellung (Cloudflare)'),
        const SizedBox(height: 12),
        _buildParagraph(
          textTheme,
          'Diese Website wird über Cloudflare Pages, einen Dienst der Cloudflare, Inc. ("Cloudflare"), ausgeliefert. Alle Inhalte sind Teil der ausgelieferten Website; es werden keine Inhalte aus einer Datenbank nachgeladen. Beim Aufruf dieser Seite verarbeitet Cloudflare automatisch technische Verbindungsdaten, insbesondere die IP-Adresse des zugreifenden Geräts, Datum und Uhrzeit des Zugriffs sowie den Browsertyp. Diese Verarbeitung ist technisch notwendig, um die Website auszuliefern; eine Auswertung zu Analyse- oder Marketingzwecken findet nicht statt.',
        ),
        const SizedBox(height: 12),
        _buildParagraph(
          textTheme,
          'Rechtsgrundlage ist Art. 6 Abs. 1 lit. f DSGVO (berechtigtes Interesse an einer technisch fehlerfreien und sicheren Bereitstellung der Website). Mit Cloudflare besteht ein Auftragsverarbeitungsvertrag (Data Processing Addendum) gemäß Art. 28 DSGVO. Eine Verarbeitung der Daten kann dabei auch auf Servern außerhalb der EU/des EWR, u. a. in den USA, stattfinden; Cloudflare ist hierfür unter dem EU-US Data Privacy Framework zertifiziert und stellt zusätzlich die EU-Standardvertragsklauseln bereit.',
        ),
        const SizedBox(height: 32),
        _buildSectionHeader(context, '3. Keine Cookies, kein Tracking'),
        const SizedBox(height: 12),
        _buildParagraph(
          textTheme,
          'Diese Website setzt keine Cookies oder vergleichbaren Technologien zu Analyse-, Tracking- oder Marketingzwecken ein. Es werden keine Analyse-Tools (z. B. Google Analytics), keine Werbedienste und keine Social-Media-Plugins eingebunden. Eine Einwilligung nach § 25 TDDDG ist daher nicht erforderlich.',
        ),
        const SizedBox(height: 32),
        _buildSectionHeader(context, '4. Ihre Rechte'),
        const SizedBox(height: 12),
        _buildParagraph(
          textTheme,
          'Ihnen stehen nach der DSGVO folgende Rechte zu: Auskunft (Art. 15), Berichtigung (Art. 16), Löschung (Art. 17), Einschränkung der Verarbeitung (Art. 18), Datenübertragbarkeit (Art. 20) sowie Widerspruch gegen die Verarbeitung (Art. 21). Wenden Sie sich hierfür gerne an die oben genannte E-Mail-Adresse. Außerdem steht Ihnen ein Beschwerderecht bei einer Datenschutz-Aufsichtsbehörde zu, z. B. bei der ${SiteContent.supervisoryAuthority}.',
        ),
      ],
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

  Widget _buildSubHeading(TextTheme textTheme, String title) {
    return Text(
      title,
      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildParagraph(TextTheme textTheme, String text) {
    return Text(text, style: textTheme.bodyMedium?.copyWith(height: 1.6));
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
