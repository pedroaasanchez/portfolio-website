import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_website/widgets/portfolio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart'; 


import 'widgets/about_me.dart';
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

// Warm amber — distinctive without being the overused teal/cyan.
const _accentColor = Color(0xFFD97706);

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  final base = ColorScheme.fromSeed(
    seedColor: _accentColor,
    brightness: brightness,
  );

  // Override surfaces for a chadrawlinson-style cleanliness:
  // dark  → near-black (no purple tint from Material defaults)
  // light → crisp off-white
  final colorScheme = base.copyWith(
    surface: isDark ? const Color(0xFF0D0D0D) : const Color(0xFFFAFAFA),
    onSurface: isDark ? const Color(0xFFF0F0F0) : const Color(0xFF111111),
    surfaceContainerLow:
        isDark ? const Color(0xFF141414) : const Color(0xFFF5F5F5),
    surfaceContainer:
        isDark ? const Color(0xFF1C1C1C) : const Color(0xFFEFEFEF),
    surfaceContainerHigh:
        isDark ? const Color(0xFF242424) : const Color(0xFFE8E8E8),
    primaryContainer:
        isDark ? const Color(0xFF1C1C1C) : const Color(0xFFFFF8EC),
    onPrimaryContainer:
        isDark ? const Color(0xFFF0F0F0) : const Color(0xFF111111),
  );

  // Apply Poppins to the entire text theme — unified across all styles.
  final baseTextTheme =
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    textTheme: GoogleFonts.poppinsTextTheme(baseTextTheme),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Pedro Sanchez — Portfolio',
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
    };

    // LayoutBuilder is the key to creating a responsive UI.
    return LayoutBuilder(builder: (context, constraints) {
      // We define a breakpoint to switch between mobile and desktop layouts.
      const double breakpoint = 785.0;
      final bool isMobile = constraints.maxWidth < breakpoint;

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
