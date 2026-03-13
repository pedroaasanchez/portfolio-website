import 'package:flutter/material.dart';
import 'package:flutter_website/models/portfolio_item.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectDetailPage extends StatelessWidget {
  final PortfolioItem item;

  const ProjectDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imageUrl!,
                      width: double.infinity,
                      height: 240,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                if (item.imageUrl != null) const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (item.featured)
                      Tooltip(
                        message: 'Featured project',
                        child: Icon(
                          Icons.star_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                      ),
                  ],
                ),
                const Divider(height: 40),
                Text(
                  item.longDescription ?? item.description,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontSize: 18, height: 1.5),
                ),
                const SizedBox(height: 32),
                if (item.technologies.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Technologies'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: item.technologies
                        .map((t) => _SharpTag(t))
                        .toList(),
                  ),
                  const SizedBox(height: 32),
                ],
                if (item.repoUrl != null || item.liveUrl != null) ...[
                  _buildSectionHeader(context, 'Links'),
                  const SizedBox(height: 12),
                  if (item.repoUrl != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const FaIcon(FontAwesomeIcons.github),
                      title: const Text('View on GitHub'),
                      subtitle: Text(item.repoUrl!),
                      onTap: () => _launch(item.repoUrl!),
                    ),
                  if (item.liveUrl != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.open_in_new),
                      title: const Text('Live demo'),
                      subtitle: Text(item.liveUrl!),
                      onTap: () => _launch(item.liveUrl!),
                    ),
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

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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
