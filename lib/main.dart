import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MyApp());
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
            seedColor: Colors.cyan,
            brightness: Brightness.light,
          ),
          textTheme: TextTheme(
            displayLarge: const TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.bold,
            ),
            titleLarge: GoogleFonts.roboto(
              fontSize: 30,
              fontStyle: FontStyle.italic,
            ),
            bodyMedium: GoogleFonts.poppins(),
            displaySmall: GoogleFonts.pacifico(),
          ),
        ),

        home: MyHomePage(),
      ),
    );
  }
}

class MyAppState extends ChangeNotifier {
  //notifyListeners();
}

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = HeroHeader();
        break;
      case 1:
        page = FavoritesPage();
        break;
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Scaffold(
          body: Row(
            children: [
              SafeArea(
                child: NavigationRail(
                  extended: constraints.maxWidth >= 1000,
                  destinations: [
                    NavigationRailDestination(
                      icon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite),
                      label: Text('Favorites'),
                    ),
                  ],
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (value) {
                    setState(() {
                      selectedIndex = value;
                    });
                  },
                ),
              ),
              Expanded(
                child: Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: page,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FavoritesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    //TODO implement
    return Placeholder();
  }
}

class HeroHeader extends StatelessWidget {
  const HeroHeader({super.key});

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder is the key to making this responsive.
    // It gives us the constraints (like max width) of the parent widget.
    return LayoutBuilder(
      builder: (context, constraints) {
        // We define a breakpoint. If the screen is narrower than this,
        // we use the mobile layout. Otherwise, we use the desktop layout.
        const double breakpoint = 600.0;
        if (constraints.maxWidth < breakpoint) {
          return _buildMobileLayout(context);
        } else {
          return _buildDesktopLayout(context);
        }
      },
    );
  }

  /// Builds the layout for narrow screens (e.g., mobile).
  Widget _buildMobileLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Using ClipRRect to make the image circular
          ClipRRect(
            borderRadius: BorderRadius.circular(100.0),
            child: Image.asset(
              'assets/images/pedro-portrait-bw.jpg',
              width: 200,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pedro Sanchez',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Applied Computer Science Graduate & Software Developer',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const LinkIcons(),
        ],
      ),
    );
  }

  /// Builds the layout for wide screens (e.g., desktop).
  Widget _buildDesktopLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 50),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Using Expanded to make the layout flexible.
          //const Spacer(), // Pushes content to the center
          ClipRRect(
             borderRadius: BorderRadius.circular(125.0),
            child: Image.asset(
              'assets/images/pedro-portrait-bw.jpg',
              width: 250,
              height: 250,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 50),
          //Spacer(),
          // Flexible allows the column to take up space but not overflow.
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Pedro Sanchez',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Text(
                  'Applied Computer Science Graduate & Software Developer',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 30),
                const LinkIcons(),
              ],
            ),
          ),
          //const Spacer(), // Pushes content to the center
        ],
      ),
    );
  }
}

class LinkIcons extends StatelessWidget {
  const LinkIcons({super.key});

  // A helper method to create a reusable IconButton.
  Widget _buildIcon(IconData icon, String url) {
    return IconButton(
      icon: FaIcon(icon),
      iconSize: 28.0,
      splashRadius: 28.0,
      onPressed: () async {
        final Uri uri = Uri.parse(url);
        if (!await launchUrl(uri)) {
          // You can add better error handling here, like a SnackBar.
          debugPrint('Could not launch $uri');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Using a Wrap widget is better than a Row for responsiveness.
    // It will automatically wrap the icons to the next line if there's
    // not enough horizontal space.
    return Wrap(
      spacing: 16.0, // Horizontal space between icons
      runSpacing: 16.0, // Vertical space if they wrap
      alignment: WrapAlignment.start,
      children: [
        _buildIcon(FontAwesomeIcons.github, 'https://github.com/pedroaasanchez'),
        _buildIcon(FontAwesomeIcons.linkedin, 'https://www.linkedin.com/in/pedroaasanchez'),
        _buildIcon(FontAwesomeIcons.envelope, 'mailto:you@example.com'),
        _buildIcon(FontAwesomeIcons.phone, 'tel:+0000000000'),
      ],
    );
  }
}