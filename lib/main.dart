import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_website/widgets/portfolio.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'personal_info.dart';
import 'site_config.dart';


import 'widgets/about_me.dart';
import 'widgets/contact.dart';
import 'widgets/footer.dart';
import 'widgets/hero_header.dart';
import 'widgets/mobile_drawer.dart';
import 'widgets/navigation_bar.dart';
import 'widgets/social_media_rail.dart';
import 'widgets/timeline.dart';


void main() async {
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
        home: const MyHomePage(),
      ),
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
