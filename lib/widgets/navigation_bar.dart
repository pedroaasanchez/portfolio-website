import 'package:flutter/material.dart';

class TopNavigationBar extends StatelessWidget {
  // A map to hold the keys for each section for easy access.
  final Map<String, GlobalKey> sectionKeys;

  const TopNavigationBar({
    super.key,
    required this.sectionKeys,
  });

  // Helper method to create a single navigation link.
  Widget _buildNavLink(BuildContext context, String title) {
    return TextButton(
      onPressed: () {
        // Find the key for the section we want to scroll to.
        final key = sectionKeys[title];
        if (key != null && key.currentContext != null) {
          // The magic happens here! Scrollable.ensureVisible scrolls
          // the view to make the widget with the given context visible.
          Scrollable.ensureVisible(
            key.currentContext!,
            duration: const Duration(milliseconds: 500), // Smooth scroll duration
            curve: Curves.easeInOut, // Make the scroll animation feel natural
          );
        }
      },
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // The bar is transparent, but we add a subtle gradient for better text visibility.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(),
            Colors.transparent,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end, // Aligns links to the right
        children: _loadNavLinks(context),
      ),
    );
  }

  List<Widget> _loadNavLinks(BuildContext context) {
    final List<Widget> links = [];
    for (var entry in sectionKeys.entries) {
      links.add(_buildNavLink(context, entry.key));
      links.add(const SizedBox(width: 20));
    }
    return links;
  }
}