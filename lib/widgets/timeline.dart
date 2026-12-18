import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_website/widgets/event_detail_page.dart';
import '../models/timeline_event.dart';
import '../services/timeline_service.dart';
import 'package:intl/intl.dart';
import '../site_config.dart';

class ExperienceTimeline extends StatelessWidget {
  final ScrollController scrollController;
  final bool isMobile;

  const ExperienceTimeline({
    super.key,
    required this.scrollController,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final timelineService = TimelineService();
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 80.0),
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SiteConfig.maxContentWidth),
        child: Column(
          children: [
            _SectionHeading(title: 'My Journey'),
            const SizedBox(height: 48),
            StreamBuilder<List<TimelineEvent?>>(
              stream: timelineService.getEvents(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Couldn\'t load experiences. Please refresh the page.'),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No experiences found.'));
                }

                final events = snapshot.data!;
                String lastYear = '';

                return Column(
                  children: List.generate(events.length, (index) {
                    final event = events[index];
                    if (event == null) {
                      return _ErrorTimelineCard(isMobile: isMobile);
                    }

                    final currentYear = DateFormat(
                      'yyyy',
                    ).format(event.startDate.toDate());
                    final bool showYear = currentYear != lastYear;
                    lastYear = currentYear;

                    return TimelineItem(
                      event: event,
                      isMobile: isMobile,
                      showYear: showYear,
                      year: currentYear,
                      scrollController: scrollController,
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class TimelineItem extends StatelessWidget {
  final TimelineEvent event;
  final bool isMobile;
  final bool showYear;
  final String year;
  final ScrollController scrollController;

  const TimelineItem({
    super.key,
    required this.event,
    required this.isMobile,
    required this.showYear,
    required this.year,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLeft = event.isWork;

    final card = AnimatedTimelineCard(
      event: event,
      scrollController: scrollController,
      isMobile: isMobile,
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showYear) _YearMarker(year: year),
          card,
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: isLeft ? card : const SizedBox()),
          SizedBox(
            width: 80,
            child: Column(
              children: [
                if (showYear) _YearMarker(year: year),
                Expanded(
                  child: Center(
                    child: Container(
                      width: 1,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: !isLeft ? card : const SizedBox()),
        ],
      ),
    );
  }
}

class AnimatedTimelineCard extends StatefulWidget {
  final TimelineEvent event;
  final ScrollController scrollController;
  final bool isMobile;

  const AnimatedTimelineCard({
    super.key,
    required this.event,
    required this.scrollController,
    required this.isMobile,
  });

  @override
  State<AnimatedTimelineCard> createState() => _AnimatedTimelineCardState();
}

class _AnimatedTimelineCardState extends State<AnimatedTimelineCard>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Ticker _visibilityTicker;
  final GlobalKey _cardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    final slideBeginOffset = widget.isMobile
        ? const Offset(0.0, 0.15)
        : Offset(widget.event.isWork ? -0.15 : 0.15, 0.0);
    _slideAnimation = Tween<Offset>(
      begin: slideBeginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Check visibility every frame so the animation responds immediately
    // during scroll, not just when scroll events fire (fixes Flutter Web timing).
    _visibilityTicker = createTicker((_) => _checkVisibility());
    _visibilityTicker.start();
  }

  void _checkVisibility() {
    if (!mounted) return;
    final renderBox = _cardKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final position = renderBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    if (position.dy < screenHeight * 0.85) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _visibilityTicker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          key: _cardKey,
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
          child: Material(
            color: colorScheme.surfaceContainerLow,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventDetailPage(event: widget.event),
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: colorScheme.primary, width: 3),
                  ),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.event.displayDate,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.event.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.event.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _YearMarker extends StatelessWidget {
  const _YearMarker({required this.year});
  final String year;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          year,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

class _ErrorTimelineCard extends StatelessWidget {
  final bool isMobile;
  const _ErrorTimelineCard({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cardContent = Container(
      margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
      color: colorScheme.errorContainer,
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'There was an error loading this experience.',
              style: TextStyle(
                color: colorScheme.onErrorContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (isMobile) return cardContent;

    return IntrinsicHeight(
      child: Row(
        children: [
          const Spacer(),
          SizedBox(width: 80, child: Container()),
          Expanded(child: cardContent),
        ],
      ),
    );
  }
}

// Shared section heading used by the timeline section.
class _SectionHeading extends StatelessWidget {
  final String title;
  const _SectionHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: 48,
          height: 3,
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }
}
