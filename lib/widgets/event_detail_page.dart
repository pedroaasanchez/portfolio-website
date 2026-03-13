import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/timeline_event.dart';

class EventDetailPage extends StatelessWidget {
  final TimelineEvent event;

  const EventDetailPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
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
                  event.title,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  event.displayDate,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Divider(height: 40),
                Text(
                  event.longDescription,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontSize: 18, height: 1.5),
                ),
                const SizedBox(height: 32),

                // Skills Section
                if (event.skills.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Skills Developed'),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: event.skills
                        .map((skill) => _SharpTag(skill))
                        .toList(),
                  ),
                  const SizedBox(height: 32),
                ],

                // Certificates Section
                if (event.certificates.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Certificates & Grades'),
                  ...event.certificates.map((cert) => ListTile(
                        leading: const Icon(Icons.school),
                        title: Text('${cert.name} (Grade: ${cert.grade})'),
                        subtitle: Text(cert.url),
                        onTap: () => {
                          if (cert.url.isNotEmpty) {_launchURL(cert.url)}},
                      )),
                  const SizedBox(height: 32),
                ],

                // Websites Section
                if (event.websites.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Related Links'),
                  ...event.websites.map((site) => ListTile(
                        leading: const Icon(Icons.link),
                        title: Text(site),
                        onTap: () => _launchURL(site),
                      )),
                ],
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

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      debugPrint('Could not launch $url');
    }
  }
}

class _SharpTag extends StatelessWidget {
  final String label;
  const _SharpTag(this.label);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
      ),
    );
  }
}