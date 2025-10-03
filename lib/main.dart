import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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
            titleLarge: GoogleFonts.roboto(
              fontSize: 30,
            ),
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

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Static sidebar for social media links.
          const SocialMediaRail(),
          // The Expanded widget takes up the remaining space for the main page content.
          Expanded(
            child: Container(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: const HeroHeader(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A custom widget for the static side rail containing social media icons.
class SocialMediaRail extends StatelessWidget {
  const SocialMediaRail({super.key});

  // Helper method to create a reusable icon button for the rail.
  Widget _buildIcon(IconData icon, String url) {
    return IconButton(
      icon: FaIcon(icon),
      iconSize: 28.0,
      splashRadius: 28.0,
      onPressed: () async {
        final Uri uri = Uri.parse(url);
        if (!await launchUrl(uri)) {
          debugPrint('Could not launch $uri');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80, // Fixed width for the rail
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        // MainAxisAlignment.center centers the icons vertically.
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildIcon(FontAwesomeIcons.github, 'https://github.com/pedroaasanchez'),
          const SizedBox(height: 20),
          _buildIcon(FontAwesomeIcons.linkedin, 'https://www.linkedin.com/in/pedroaasanchez'),
          const SizedBox(height: 20),
          _buildIcon(FontAwesomeIcons.envelope, 'mailto:you@example.com'),
          const SizedBox(height: 20),
          _buildIcon(FontAwesomeIcons.phone, 'tel:+0000000000'),
        ],
      ),
    );
  }
}


class HeroHeader extends StatelessWidget {
  const HeroHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double breakpoint = 600.0;
        if (constraints.maxWidth < breakpoint) {
          return _buildMobileLayout(context);
        } else {
          return _buildDesktopLayout(context);
        }
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildPortraitImage(200.0),
          const SizedBox(height: 24),
          _buildInfoColumn(context, isMobile: true),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 50),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildPortraitImage(250.0),
          const SizedBox(width: 50),
          Flexible(
            child: _buildInfoColumn(context, isMobile: false),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitImage(double size) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.asset(
        'assets/images/pedro-portrait-bw.jpg',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildInfoColumn(BuildContext context, {required bool isMobile}) {
    final crossAxisAlignment =
        isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = isMobile ? TextAlign.center : TextAlign.start;

    final nameStyle = isMobile
        ? Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold);

    final titleStyle = isMobile
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.titleLarge;

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Pedro Sanchez',
          style: nameStyle,
          textAlign: textAlign,
        ),
        SizedBox(height: isMobile ? 12 : 20),
        Text(
          'Applied Computer Science Graduate & Software Developer',
          style: titleStyle,
          textAlign: textAlign,
        ),
        // The LinkIcons widget is no longer here.
      ],
    );
  }
}