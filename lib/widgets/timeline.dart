import 'package:flutter/material.dart';

// --- Data Model ---
// A simple class to hold the data for each event on the timeline.
class TimelineEvent {
  final String date;
  final String title;
  final String description;
  final bool isWork; // Determines if it's a work or academic event

  const TimelineEvent({
    required this.date,
    required this.title,
    required this.description,
    required this.isWork,
  });
}

// --- Main Timeline Widget ---
class ExperienceTimeline extends StatefulWidget {
  const ExperienceTimeline({super.key});

  @override
  State<ExperienceTimeline> createState() => _ExperienceTimelineState();
}

class _ExperienceTimelineState extends State<ExperienceTimeline> {
  // A scroll controller to detect when the user scrolls.
  late final ScrollController _scrollController;

  // The list of all your experiences, ordered from newest to oldest.
  // I've extracted these from your CV.
  final List<TimelineEvent> events = [
    const TimelineEvent(
      date: 'Nov 2025',
      title: 'Computer Science Degree',
      description: 'Conclusion of Bachelor\'s Degree in Applied Computer Science at the HTW Berlin',
      isWork: false,
    ),
    const TimelineEvent(
      date: 'Since Aug 2024',
      title: 'IT Administrator',
      description: 'Equal Rights Beyond Borders e.V., Berlin',
      isWork: true,
    ),
    const TimelineEvent(
      date: 'Since Mar 2024',
      title: 'Software Developer',
      description: 'Code ThatValue GmbH, Berlin',
      isWork: true,
    ),
    const TimelineEvent(
      date: 'Jan 2024 - May 2024',
      title: 'Exchange Semester',
      description: 'Kwantlen Polytechnic University, Vancouver',
      isWork: false,
    ),
    const TimelineEvent(
      date: '2023',
      title: 'Duolingo English Test',
      description: 'Achieved Level C1',
      isWork: false,
    ),
    const TimelineEvent(
      date: 'Mar 2021 - Aug 2022',
      title: 'Courier',
      description: 'Takeaway Express GmbH, Berlin',
      isWork: true,
    ),
    const TimelineEvent(
      date: 'Since Oct 2021',
      title: 'Applied Computer Science',
      description: 'HTW-Berlin',
      isWork: false,
    ),
     const TimelineEvent(
      date: '2019',
      title: 'TELC German Test',
      description: 'Achieved Level C1',
      isWork: false,
    ),
    const TimelineEvent(
      date: 'Apr 2018 - Oct 2019',
      title: 'Cook',
      description: 'Café Kremanski, Berlin',
      isWork: true,
    ),
    const TimelineEvent(
      date: '2016',
      title: 'Philosophy Studies',
      description: 'University of Campinas, Brazil',
      isWork: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Helper to get the year from a date string like 'Since Aug 2024' -> '2024'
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
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final currentYear = _getYear(event.date);
                // Check if the year is different from the previous event's year.
                final bool showYear = index == 0 ||
                    currentYear != _getYear(events[index - 1].date);

                return TimelineItem(
                  event: event,
                  scrollController: _scrollController,
                  showYear: showYear,
                  year: currentYear,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Timeline Item Row Widget ---
class TimelineItem extends StatelessWidget {
  const TimelineItem({
    super.key,
    required this.event,
    required this.scrollController,
    required this.showYear,
    required this.year,
  });

  final TimelineEvent event;
  final ScrollController scrollController;
  final bool showYear;
  final String year;

  @override
  Widget build(BuildContext context) {
    final bool isLeft = event.isWork;

    // The main row structure for a single event.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left side card (Work Experience)
          Expanded(
            child: isLeft
                ? AnimatedTimelineCard(
                    event: event, scrollController: scrollController)
                : const SizedBox(),
          ),
          // Center line and year marker
          SizedBox(
            width: 80,
            child: Column(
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
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  )
                else
                  Container(height: 28), // Placeholder to maintain spacing
                const Expanded(
                  child: VerticalDivider(
                    thickness: 2,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          // Right side card (Academic)
          Expanded(
            child: !isLeft
                ? AnimatedTimelineCard(
                    event: event, scrollController: scrollController)
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}

// --- Animated Card Widget ---
class AnimatedTimelineCard extends StatefulWidget {
  final TimelineEvent event;
  final ScrollController scrollController;

  const AnimatedTimelineCard({
    super.key,
    required this.event,
    required this.scrollController,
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
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _slideAnimation = Tween<Offset>(
            begin: Offset(widget.event.isWork ? -0.2 : 0.2, 0.0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Listen to scroll events to trigger animation.
    widget.scrollController.addListener(_onScroll);

    // Check initial position after the first frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  void _onScroll() {
    if (!mounted || _controller.isCompleted) return;

    final RenderBox? renderBox =
        _cardKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final position = renderBox.localToGlobal(Offset.zero);
      final screenHeight = MediaQuery.of(context).size.height;

      // Trigger animation if the card is coming into the viewport.
      // The `* 0.8` means it triggers when 80% of the card is visible.
      if (position.dy < screenHeight * 0.8) {
        if (_controller.status != AnimationStatus.forward && _controller.status != AnimationStatus.completed) {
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
                      fontWeight: FontWeight.bold, fontSize: 16),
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