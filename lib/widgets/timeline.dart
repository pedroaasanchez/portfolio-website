import 'package:flutter/material.dart';
import '../models/timeline_event.dart';
import '../services/timeline_service.dart';

// --- Main Timeline Widget (Refactored for Firestore Stream) ---
class ExperienceTimeline extends StatefulWidget {
  final ScrollController scrollController;
  final bool isMobile;

  const ExperienceTimeline({
    super.key,
    required this.scrollController,
    required this.isMobile,
  });

  @override
  State<ExperienceTimeline> createState() => _ExperienceTimelineState();
}

class _ExperienceTimelineState extends State<ExperienceTimeline> {
  final TimelineService _timelineService = TimelineService();
  late Stream<List<TimelineEvent>> _eventsStream;

  @override
  void initState() {
    super.initState();
    _eventsStream = _timelineService.getEvents();
  }

  String _getYear(String date) {
    final parts = date.split(' ');
    return parts.last;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 48.0),
      child: Column(
        children: [
          Text(
            'My Journey',
            style: Theme.of(context)
                .textTheme
                .displaySmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          // **KEY CHANGE**: Use StreamBuilder to listen for real-time data.
          StreamBuilder<List<TimelineEvent>>(
            stream: _eventsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No experiences found.'));
              }

              final events = snapshot.data!;
              // Sort events by date before displaying
              events.sort((a, b) => b.date.compareTo(a.date));

              return Column(
                children: events.asMap().entries.map((entry) {
                  int index = entry.key;
                  TimelineEvent event = entry.value;
                  final currentYear = _getYear(event.date);
                  final bool showYear = index == 0 ||
                      currentYear != _getYear(events[index - 1].date);

                  return TimelineItem(
                    event: event,
                    scrollController: widget.scrollController,
                    showYear: showYear,
                    year: currentYear,
                    isMobile: widget.isMobile,
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}


// --- Timeline Item Row Widget (Now Responsive) ---
class TimelineItem extends StatelessWidget {
  const TimelineItem({
    super.key,
    required this.event,
    required this.scrollController,
    required this.showYear,
    required this.year,
    required this.isMobile,
  });

  final TimelineEvent event;
  final ScrollController scrollController;
  final bool showYear;
  final String year;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    // We choose which layout to build based on the isMobile flag.
    if (isMobile) {
      return _buildMobileTimelineItem(context);
    } else {
      return _buildDesktopTimelineItem(context);
    }
  }

  // The original desktop layout with left/right cards.
  Widget _buildDesktopTimelineItem(BuildContext context) {
    final bool isLeft = event.isWork;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: isLeft
                ? AnimatedTimelineCard(
                    event: event,
                    scrollController: scrollController,
                    isMobile: isMobile,
                  )
                : const SizedBox(),
          ),
          SizedBox(width: 80, child: _buildYearMarker(context)),
          Expanded(
            child: !isLeft
                ? AnimatedTimelineCard(
                    event: event,
                    scrollController: scrollController,
                    isMobile: isMobile,
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  // A new, single-column layout for mobile.
  Widget _buildMobileTimelineItem(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 80, child: _buildYearMarker(context)),
          Expanded(
            child: AnimatedTimelineCard(
              event: event,
              scrollController: scrollController,
              isMobile: isMobile,
            ),
          ),
        ],
      ),
    );
  }

  // Extracted the center column to a reusable method.
  Widget _buildYearMarker(BuildContext context) {
    return Column(
      children: [
        if (showYear)
          Container(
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
          )
        else
          Container(),
        const Expanded(
          child: VerticalDivider(thickness: 2, color: Colors.grey),
        ),
      ],
    );
  }
}

// --- Animated Card Widget (Slightly modified) ---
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

    // The slide animation now depends on the layout.
    final beginOffset = widget.isMobile
        ? const Offset(0.2, 0.0)
        : Offset(widget.event.isWork ? -0.2 : 0.2, 0.0);
    _slideAnimation = Tween<Offset>(
      begin: beginOffset,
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
        if (_controller.status != AnimationStatus.forward &&
            _controller.status != AnimationStatus.completed) {
          _controller.forward();
        }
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
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.event.date,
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
    );
  }
}
