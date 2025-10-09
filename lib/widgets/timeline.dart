import 'package:flutter/material.dart';
import 'package:flutter_website/widgets/event_detail_page.dart';
import '../models/timeline_event.dart';
import '../services/timeline_service.dart';
import 'package:intl/intl.dart';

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

    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 48.0),
      child: Column(
        children: [
          Text(
            'My Journey',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          StreamBuilder<List<TimelineEvent?>>(
            stream: timelineService.getEvents(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No experiences found.'));
              }

              final events = snapshot.data!;
              String lastYear = "";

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
                    // The isMobile flag is passed down from the parent.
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

    // Use AnimatedTimelineCard, passing the event and controller.
    final card = AnimatedTimelineCard(
      event: event,
      scrollController: scrollController,
      isMobile: isMobile,
    );

    if (isMobile) {
      // Mobile layout: A simple leftside-aligned column.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showYear) _YearMarker(year: year),
          card,
        ],
      );
    }

    // Desktop layout: The left/right split.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left side card (Work Experience)
          Expanded(child: isLeft ? card : const SizedBox()),
          // Center line and year marker
          SizedBox(
            width: 80,
            child: Column(
              children: [
                if (showYear) _YearMarker(year: year),
                const Expanded(
                  child: VerticalDivider(thickness: 2, color: Colors.grey),
                ),
              ],
            ),
          ),
          // Right side card (Academic)
          Expanded(child: !isLeft ? card : const SizedBox()),
        ],
      ),
    );
  }
}

// --- Re-implemented Animated Card Widget ---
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
        ? const Offset(0.0, 0.2)
        : Offset(widget.event.isWork ? -0.2 : 0.2, 0.0);

    _slideAnimation = Tween<Offset>(
      begin: slideBeginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    widget.scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  void _onScroll() {
    if (!mounted || _controller.isCompleted) return;
    final RenderBox? renderBox =
        _cardKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final position = renderBox.localToGlobal(Offset.zero);
      final screenHeight = MediaQuery.of(context).size.height;
      if (position.dy < screenHeight * 0.8) {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Card(
          key: _cardKey,
          margin: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          elevation: 4.0,
          clipBehavior:
              Clip.antiAlias, // Clips the ink splash to the card's shape
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EventDetailPage(event: widget.event),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.event.displayDate,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    widget.event.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(widget.event.description),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A small helper widget for the year marker.
class _YearMarker extends StatelessWidget {
  const _YearMarker({required this.year});
  final String year;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        year,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// The error card from your file, unchanged.
class _ErrorTimelineCard extends StatelessWidget {
  final bool isMobile;
  const _ErrorTimelineCard({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    // ... same implementation as your provided file
    final cardContent = Card(
      margin: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
      color: Theme.of(context).colorScheme.errorContainer,
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'There was an error loading this experience.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (isMobile) {
      return cardContent;
    }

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
