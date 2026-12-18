import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_website/personal_info.dart';
import 'package:flutter_website/widgets/about_me.dart';
import 'package:flutter_website/widgets/contact.dart';
import 'package:flutter_website/widgets/footer.dart';
import 'package:flutter_website/widgets/hero_header.dart';
import 'package:flutter_website/widgets/legal_page.dart';

// Smoke test for the static (non-Firestore) sections: they must lay out
// without overflow at phone, tablet and desktop widths, and the footer must
// open the legal page. Firestore-backed sections need Firebase, so they're
// left out here.
void main() {
  const sizes = {
    'phone': Size(375, 812),
    'tablet': Size(820, 1180),
    'desktop': Size(1440, 900),
  };

  for (final entry in sizes.entries) {
    testWidgets('static sections lay out on ${entry.key}', (tester) async {
      tester.view.physicalSize = entry.value;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(children: [
              HeroHeader(isMobile: entry.value.width < 785),
              const AboutMeSection(),
              const ContactSection(),
              const Footer(),
            ]),
          ),
        ),
      ));

      expect(tester.takeException(), isNull);
      expect(find.text(PersonalInfo.displayName), findsOneWidget);
      expect(find.text('About Me'), findsOneWidget);
      expect(find.text('Get in touch'), findsOneWidget);
    });
  }

  testWidgets('footer opens the legal page', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Footer())));
    await tester.tap(find.text('Datenschutz'));
    await tester.pumpAndSettle();
    expect(find.byType(LegalPage), findsOneWidget);
  });
}
