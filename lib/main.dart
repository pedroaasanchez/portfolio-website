import 'package:flutter/material.dart';
import 'package:flutter_website/widgets/about_me.dart';
import 'package:flutter_website/widgets/hero_header.dart';
import 'package:flutter_website/widgets/navigation_bar.dart';
import 'package:flutter_website/widgets/social_media_rail.dart';
import 'package:flutter_website/widgets/timeline.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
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
            bodyMedium: GoogleFonts.poppins(),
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

  @override
  Widget build(BuildContext context) {
    final sectionKeys = {
      'Home': _heroHeaderKey,
      'About Me': _aboutMeKey,
      'Experience': _experienceKey,
    };

    return Scaffold(
      body: Row(
        children: [
          // Static sidebar for social media links.
          const SocialMediaRail(),
          // The Expanded widget takes up the remaining space for the main page content.
          Expanded(
            child: Container(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Stack(
                children: [
                  // 1. The main scrollable content
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        // We wrap each section in a Container and assign its key.
                        Container(key: _heroHeaderKey, child: HeroHeader()),
                        Container(key: _aboutMeKey, child: AboutMeSection()),
                        SizedBox(
                          key: _experienceKey,
                          height: MediaQuery.of(context).size.height,
                          child: ExperienceTimeline(),
                          ),
                      ],
                    ),
                  ),
                  // 2. The navigation bar, positioned at the top.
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
}
