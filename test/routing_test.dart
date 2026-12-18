import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_website/main.dart';
import 'package:flutter_website/models/portfolio_item.dart';
import 'package:flutter_website/models/timeline_event.dart';
import 'package:flutter_website/widgets/event_detail_page.dart';
import 'package:flutter_website/widgets/project_detail_page.dart';

// Firestore-free: items are passed as route arguments, as the list does.
void main() {
  final item = PortfolioItem.fromJson({
    'id': 'example-project',
    'title': 'Example Project',
    'lastUpdate': Timestamp(0, 0),
  });
  final event = TimelineEvent.fromJson({
    'id': 'example-role',
    'title': 'Example Role',
    'startDate': Timestamp(0, 0),
  });

  Future<void> open(WidgetTester tester, String name, Object arg) async {
    await tester.pumpWidget(MaterialApp(
      home: const SizedBox(), // stands in for the Firestore-backed home page
      onGenerateRoute: generateRoute,
    ));
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed(name, arguments: arg);
    await tester.pumpAndSettle();
  }

  testWidgets('/projects/<id> opens the project page', (tester) async {
    await open(tester, '/projects/example-project', item);
    expect(find.byType(ProjectDetailPage), findsOneWidget);
  });

  testWidgets('/experience/<id> opens the experience page', (tester) async {
    await open(tester, '/experience/example-role', event);
    expect(find.byType(EventDetailPage), findsOneWidget);
  });

  test('unknown paths are not routed', () {
    expect(generateRoute(const RouteSettings(name: '/nope/x/y')), isNull);
    expect(generateRoute(const RouteSettings(name: '/projects')), isNull);
  });
}
