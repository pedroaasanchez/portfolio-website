import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:flutter_website/widgets/portfolio.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'personal_info.dart';
import 'models/portfolio_item.dart';
import 'models/timeline_event.dart';
import 'services/portfolio_service.dart';
import 'services/timeline_service.dart';
import 'site_config.dart';


import 'widgets/about_me.dart';
import 'widgets/contact.dart';
import 'widgets/event_detail_page.dart';
import 'widgets/footer.dart';
import 'widgets/hero_header.dart';
import 'widgets/mobile_drawer.dart';
import 'widgets/navigation_bar.dart';
import 'widgets/project_detail_page.dart';
import 'widgets/social_media_rail.dart';
import 'widgets/timeline.dart';


void main() async {
  // Clean URLs (/projects/<id>) instead of /#/projects/<id>.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  final base = ColorScheme.fromSeed(
    seedColor: SiteConfig.accentColor,
    brightness: brightness,
  );

  // Override surfaces for a chadrawlinson-style cleanliness — see
  // SiteConfig for the dark/light surface colors themselves.
  final colorScheme = base.copyWith(
    surface: isDark ? SiteConfig.darkSurface : SiteConfig.lightSurface,
    onSurface: isDark ? SiteConfig.darkOnSurface : SiteConfig.lightOnSurface,
    surfaceContainerLow: isDark
        ? SiteConfig.darkSurfaceContainerLow
        : SiteConfig.lightSurfaceContainerLow,
    surfaceContainer: isDark
        ? SiteConfig.darkSurfaceContainer
        : SiteConfig.lightSurfaceContainer,
    surfaceContainerHigh: isDark
        ? SiteConfig.darkSurfaceContainerHigh
        : SiteConfig.lightSurfaceContainerHigh,
    primaryContainer: isDark
        ? SiteConfig.darkPrimaryContainer
        : SiteConfig.lightPrimaryContainer,
    onPrimaryContainer: isDark
        ? SiteConfig.darkOnPrimaryContainer
        : SiteConfig.lightOnPrimaryContainer,
  );

  final baseTextTheme =
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    textTheme: SiteConfig.buildTextTheme(baseTextTheme),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: PersonalInfo.siteTitle,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        onGenerateRoute: generateRoute,
      ),
    );
  }
}

/// Maps URLs to pages. A detail page opened from the list gets its item as
/// [RouteSettings.arguments]; a direct link or refresh loads it by id.
Route<void>? generateRoute(RouteSettings settings) {
  final segments = Uri.parse(settings.name ?? '/').pathSegments;
  final Widget? page = switch (segments) {
    [] => const MyHomePage(),
    ['projects', final id] => _Loader<PortfolioItem>(
        initial: settings.arguments as PortfolioItem?,
        load: () => PortfolioService().getItem(id),
        builder: (item) => ProjectDetailPage(item: item),
      ),
    ['experience', final id] => _Loader<TimelineEvent>(
        initial: settings.arguments as TimelineEvent?,
        load: () => TimelineService().getEvent(id),
        builder: (event) => EventDetailPage(event: event),
      ),
    _ => null, // Unknown URLs fall back to the home page.
  };
  return page == null
      ? null
      : MaterialPageRoute(settings: settings, builder: (_) => page);
}

class _Loader<T extends Object> extends StatefulWidget {
  final T? initial;
  final Future<T?> Function() load;
  final Widget Function(T) builder;

  const _Loader({this.initial, required this.load, required this.builder});

  @override
  State<_Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T extends Object> extends State<_Loader<T>> {
  // Fetched once, so rebuilds (e.g. window resizes) don't refetch.
  late final Future<T?> _future =
      widget.initial != null ? Future.value(widget.initial) : widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T?>(
      future: _future,
      initialData: widget.initial,
      builder: (context, snapshot) {
        if (snapshot.hasData) return widget.builder(snapshot.data as T);
        return Scaffold(
          appBar: AppBar(),
          body: Center(
            child: snapshot.connectionState == ConnectionState.waiting
                ? const CircularProgressIndicator()
                : const Text('Not found.'),
          ),
        );
      },
    );
  }
}

class MyAppState extends ChangeNotifier {}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final GlobalKey _heroHeaderKey = GlobalKey();
  final GlobalKey _aboutMeKey = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _portfolioKey = GlobalKey(); 
  final GlobalKey _contactKey = GlobalKey();

  // The single scroll controller for the entire page.
  late final ScrollController _scrollController;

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

  @override
  Widget build(BuildContext context) {
    final sectionKeys = {
      'Home': _heroHeaderKey,
      'About Me': _aboutMeKey,
      'Experience': _experienceKey,
      'Portfolio': _portfolioKey,
      'Contact': _contactKey,
    };

    // LayoutBuilder is the key to creating a responsive UI.
    return LayoutBuilder(builder: (context, constraints) {
      // We define a breakpoint to switch between mobile and desktop layouts.
      final bool isMobile = constraints.maxWidth < SiteConfig.mobileBreakpoint;

      // This is the main content, shared by both layouts.
      final mainContent = SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            Container(
                key: _heroHeaderKey, child: HeroHeader(isMobile: isMobile)),
            Container(key: _aboutMeKey, child: const AboutMeSection()),
            Container(
              key: _experienceKey,
              child: ExperienceTimeline(
                scrollController: _scrollController,
                isMobile: isMobile,
              ),
            ),
            Container(
              key: _portfolioKey,
              child: const PortfolioSection(),
            ),
            Container(key: _contactKey, child: const ContactSection()),
            const Footer(),
          ],
        ),
      );

      if (isMobile) {
        // --- MOBILE LAYOUT ---
        return Scaffold(
          // On mobile, we use an AppBar with a "hamburger" menu icon.
          appBar: AppBar(
            backgroundColor:
                Theme.of(context).colorScheme.surface.withValues(),
            elevation: 0,
          ),
          // The Drawer is the slide-out menu.
          drawer: MobileDrawer(sectionKeys: sectionKeys),
          body: mainContent,
        );
      } else {
        // --- DESKTOP LAYOUT ---
        return Scaffold(
          body: Row(
            children: [
              const SocialMediaRail(),
              Expanded(
                child: Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Stack(
                    children: [
                      mainContent,
                      // The top navigation bar is positioned on top of the content.
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: TopNavigationBar(sectionKeys: sectionKeys),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }
    });
  }
}
