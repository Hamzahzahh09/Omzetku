import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/app/app.dart';
import 'package:omzetku/data/providers.dart';
import 'package:omzetku/domain/models/business_profile.dart';
import 'package:omzetku/domain/models/taxpayer_type.dart';

import '../support/fake_profile_repository.dart';

void main() {
  Finder appBarTitle(String title) => find.widgetWithText(AppBar, title);

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            FakeProfileRepository(
              initial: const BusinessProfile(
                businessName: 'Warung Bu Sri',
                taxpayerType: TaxpayerType.individual,
              ),
            ),
          ),
        ],
        child: const OmzetKuApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens on Beranda with three bottom tabs', (tester) async {
    await pumpApp(tester);

    expect(find.byType(NavigationDestination), findsNWidgets(3));
    for (final label in ['Beranda', 'Transaksi', 'Pengaturan']) {
      expect(find.widgetWithText(NavigationDestination, label), findsOneWidget);
    }
    expect(appBarTitle('Beranda'), findsOneWidget);
  });

  testWidgets('switches screens when a tab is tapped', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Transaksi'));
    await tester.pumpAndSettle();
    expect(appBarTitle('Transaksi'), findsOneWidget);
    expect(appBarTitle('Beranda'), findsNothing);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Pengaturan'));
    await tester.pumpAndSettle();
    expect(appBarTitle('Pengaturan'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Beranda'));
    await tester.pumpAndSettle();
    expect(appBarTitle('Beranda'), findsOneWidget);
  });
}
