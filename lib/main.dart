import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_website/widgets/portfolio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart'; 


import 'widgets/about_me.dart';
import 'widgets/hero_header.dart';
import 'widgets/mobile_drawer.dart';
import 'widgets/navigation_bar.dart';
import 'widgets/social_media_rail.dart';
import 'widgets/timeline.dart';

const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyDJBZt6rgOdOh_kOTFs3teOBvZgpYTZtm0",
  authDomain: "portfolio-website-f94d3.firebaseapp.com",
  projectId: "portfolio-website-f94d3",
  storageBucket: "portfolio-website-f94d3.firebasestorage.app",
  messagingSenderId: "99606847253",
  appId: "1:99606847253:web:cf40745b65006b428a931c",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Portfolio App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          textTheme: TextTheme(
            displayLarge: const TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.bold,
            ),
            titleLarge: GoogleFonts.roboto(fontSize: 30),
            bodyMedium: GoogleFonts.poppins(fontSize: 20),
            displaySmall: GoogleFonts.poppins(),
          ),
        ),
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
