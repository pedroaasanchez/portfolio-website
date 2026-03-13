import 'package:flutter/material.dart';

class MobileDrawer extends StatelessWidget {
  final Map<String, GlobalKey> sectionKeys;
  const MobileDrawer({super.key, required this.sectionKeys});

  // Helper method to create a navigation link inside the drawer.
  Widget _buildNavLink(
      BuildContext context, String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.onSurface),
      title: Text(title),
      onTap: () {
        // Close the drawer first
        Navigator.of(context).pop();

        // Scroll to the section
        final key = sectionKeys[title];
        if (key != null && key.currentContext != null) {
          Scrollable.ensureVisible(
            key.currentContext!,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildNavLink(context, 'Home', Icons.home),
          _buildNavLink(context, 'About Me', Icons.person),
          _buildNavLink(context, 'Experience', Icons.work_history),
          _buildNavLink(context, 'Portfolio', Icons.folder),
        ],
      ),
    );
  }
}
