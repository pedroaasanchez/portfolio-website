import 'dart:ui';
import 'package:flutter/material.dart';
import '../personal_info.dart';

class TopNavigationBar extends StatelessWidget {
  final Map<String, GlobalKey> sectionKeys;

  const TopNavigationBar({super.key, required this.sectionKeys});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: Theme.of(context)
              .colorScheme
              .surface
              .withValues(alpha: 0.85),
          padding:
              const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  PersonalInfo.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                ),
              ),
              ...sectionKeys.entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(left: 32),
                  child: _NavLink(title: e.key, sectionKey: e.value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String title;
  final GlobalKey sectionKey;

  const _NavLink({required this.title, required this.sectionKey});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (widget.sectionKey.currentContext != null) {
            Scrollable.ensureVisible(
              widget.sectionKey.currentContext!,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: _hovered
                        ? primary
                        : onSurface.withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: 3),
            AnimatedOpacity(
              opacity: _hovered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 180),
              child: Container(height: 2, color: primary),
            ),
          ],
        ),
      ),
    );
  }
}
