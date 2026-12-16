import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/app/app.dart';
import 'package:omzetku/app/router.dart';
import 'package:omzetku/data/providers.dart';
import 'package:omzetku/domain/models/business_profile.dart';
import 'package:omzetku/domain/models/taxpayer_type.dart';
import 'package:omzetku/domain/repositories/profile_repository.dart';
import 'package:omzetku/features/onboarding/screens/onboarding_screen.dart';
import 'package:omzetku/features/onboarding/widgets/profile_form.dart';

import '../data/test_database.dart';
import '../support/fake_profile_repository.dart';

const _profile = BusinessProfile(
  businessName: 'Warung Bu Sri',
  taxpayerType: TaxpayerType.individual,
);

void main() {
  group('redirectFor', () {
    test('loading keeps the app on the splash screen', () {
      for (final location in [
        AppRoutes.dashboard,
        AppRoutes.onboarding,
        AppRoutes.settings,
      ]) {
        expect(
          redirectFor(ProfileGate.loading, location),
          AppRoutes.splash,
          reason: location,
        );
      }
      expect(redirectFor(ProfileGate.loading, AppRoutes.splash), isNull);
    });

    test('without a profile every location goes to onboarding', () {
      for (final location in [
        AppRoutes.splash,
        AppRoutes.dashboard,
        AppRoutes.transactions,
        AppRoutes.profileEdit,
      ]) {
        expect(
          redirectFor(ProfileGate.needsOnboarding, location),
          AppRoutes.onboarding,
          reason: location,
        );
      }
      expect(
        redirectFor(ProfileGate.needsOnboarding, AppRoutes.onboarding),
        isNull,
      );
    });

    test('with a profile, splash and onboarding go to Beranda', () {
      expect(
        redirectFor(ProfileGate.ready, AppRoutes.splash),
        AppRoutes.dashboard,
      );
      expect(
        redirectFor(ProfileGate.ready, AppRoutes.onboarding),
        AppRoutes.dashboard,
      );
      for (final location in [
        AppRoutes.dashboard,
        AppRoutes.transactions,
        AppRoutes.settings,
        AppRoutes.profileEdit,
      ]) {
        expect(redirectFor(ProfileGate.ready, location), isNull);
      }
    });

    test('profileGateOf maps the profile state', () {
      expect(profileGateOf(const AsyncLoading()), ProfileGate.loading);
      expect(
        profileGateOf(AsyncError(Exception('db'), StackTrace.empty)),
        ProfileGate.loading,
      );
      expect(profileGateOf(const AsyncData(null)), ProfileGate.needsOnboarding);
      expect(profileGateOf(const AsyncData(_profile)), ProfileGate.ready);
    });
  });

  group('app start', () {
    Widget app(ProfileRepository repository) => ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      child: const OmzetKuApp(),
    );

    Finder onboarding() => find.byType(OnboardingScreen);
    Finder shell() => find.byType(NavigationBar);

    testWidgets('without a profile opens onboarding', (tester) async {
      await tester.pumpWidget(app(FakeProfileRepository()));
      await tester.pumpAndSettle();

      expect(onboarding(), findsOneWidget);
      expect(find.text('Selamat datang di OmzetKu'), findsOneWidget);
      expect(shell(), findsNothing);
    });

    testWidgets('with a profile opens Beranda', (tester) async {
      await tester.pumpWidget(app(FakeProfileRepository(initial: _profile)));
      await tester.pumpAndSettle();

      expect(onboarding(), findsNothing);
      expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);
    });

    testWidgets('shows neither onboarding nor Beranda while loading', (
      tester,
    ) async {
      final repository = FakeProfileRepository(startPending: true);
      await tester.pumpWidget(app(repository));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(onboarding(), findsNothing);
      expect(shell(), findsNothing);

      repository.emit(_profile);
      await tester.pumpAndSettle();
      expect(onboarding(), findsNothing);
      expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);
    });

    testWidgets('saving the onboarding form moves to Beranda', (tester) async {
      final repository = FakeProfileRepository();
      await tester.pumpWidget(app(repository));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Nama usaha'),
        'Warung Bu Sri',
      );
      await tester.tap(find.text('Orang pribadi'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
      await tester.pumpAndSettle();

      expect(repository.saved, [_profile]);
      expect(onboarding(), findsNothing);
      expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);
    });

    testWidgets('Pengaturan > Profil usaha edits the profile', (tester) async {
      final repository = FakeProfileRepository(initial: _profile);
      await tester.pumpWidget(app(repository));
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Pengaturan'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Warung Bu Sri · Orang pribadi'), findsOneWidget);

      await tester.tap(find.text('Profil usaha'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileForm), findsOneWidget);
      expect(shell(), findsNothing, reason: 'form covers the bottom bar');

      await tester.enterText(
        find.widgetWithText(TextField, 'Nama usaha'),
        'Toko Sri',
      );
      await tester.tap(find.text('PT Perorangan'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(repository.saved.last.businessName, 'Toko Sri');
      expect(find.byType(ProfileForm), findsNothing);
      expect(find.text('Toko Sri · PT Perorangan'), findsOneWidget);
      expect(find.text('Profil usaha disimpan'), findsOneWidget);
    });
  });

  testWidgets('reopening the app after onboarding skips onboarding', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    Widget app() => ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const OmzetKuApp(),
    );

    // First run: complete onboarding against the real drift repository.
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama usaha'),
      'Warung Bu Sri',
    );
    await tester.tap(find.text('Orang pribadi'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);

    // Close the app, then open it again on the same database.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(app());
    await tester.pump();
    expect(find.byType(OnboardingScreen), findsNothing);
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.widgetWithText(AppBar, 'Beranda'), findsOneWidget);
  });
}
