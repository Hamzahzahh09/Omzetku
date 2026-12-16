import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/domain/models/business_profile.dart';
import 'package:omzetku/domain/models/taxpayer_type.dart';
import 'package:omzetku/features/onboarding/tax_warnings.dart';
import 'package:omzetku/features/onboarding/widgets/profile_form.dart';

void main() {
  Future<void> pumpForm(
    WidgetTester tester, {
    String submitLabel = 'Lanjut',
    BusinessProfile? initialProfile,
    Future<void> Function(BusinessProfile profile)? onSubmit,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileForm(
            submitLabel: submitLabel,
            initialProfile: initialProfile,
            currentYear: 2026,
            onSubmit: onSubmit ?? (_) async {},
          ),
        ),
      ),
    );
  }

  Finder button(String label) => find.widgetWithText(FilledButton, label);

  bool isEnabled(WidgetTester tester, [String label = 'Lanjut']) =>
      tester.widget<FilledButton>(button(label)).onPressed != null;

  Finder nameField() => find.widgetWithText(TextField, 'Nama usaha');

  Finder yearField() =>
      find.widgetWithText(TextField, 'Tahun terdaftar (opsional)');

  Future<void> chooseType(WidgetTester tester, String label) async {
    final tile = find.widgetWithText(RadioListTile<TaxpayerType>, label);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump();
  }

  Future<void> toggleFreeProfession(WidgetTester tester) async {
    final tile = find.byType(SwitchListTile);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump();
  }

  Finder warning(TaxWarning w) => find.text(w.message);

  group('Lanjut button', () {
    testWidgets('is disabled when the form is empty', (tester) async {
      await pumpForm(tester);
      expect(isEnabled(tester), isFalse);
    });

    testWidgets('stays disabled with only a name', (tester) async {
      await pumpForm(tester);
      await tester.enterText(nameField(), 'Warung Bu Sri');
      await tester.pump();
      expect(isEnabled(tester), isFalse);
    });

    testWidgets('stays disabled with only a taxpayer type', (tester) async {
      await pumpForm(tester);
      await chooseType(tester, 'Orang pribadi');
      expect(isEnabled(tester), isFalse);
    });

    testWidgets('is enabled with a name and a taxpayer type', (tester) async {
      await pumpForm(tester);
      await tester.enterText(nameField(), 'Warung Bu Sri');
      await chooseType(tester, 'Orang pribadi');
      expect(isEnabled(tester), isTrue);
    });

    testWidgets('a name of only spaces does not count', (tester) async {
      await pumpForm(tester);
      await tester.enterText(nameField(), '   ');
      await chooseType(tester, 'PT Perorangan');
      expect(isEnabled(tester), isFalse);
    });

    testWidgets('is disabled again after clearing the name', (tester) async {
      await pumpForm(tester);
      await tester.enterText(nameField(), 'Warung');
      await chooseType(tester, 'Orang pribadi');
      await tester.enterText(nameField(), '');
      await tester.pump();
      expect(isEnabled(tester), isFalse);
    });
  });

  group('warnings', () {
    testWidgets('none for Orang pribadi and PT Perorangan', (tester) async {
      await pumpForm(tester);
      for (final label in ['Orang pribadi', 'PT Perorangan']) {
        await chooseType(tester, label);
        for (final w in TaxWarning.values) {
          expect(warning(w), findsNothing, reason: '$label: ${w.name}');
        }
      }
    });

    testWidgets('Lainnya shows the transition period warning', (tester) async {
      await pumpForm(tester);
      await chooseType(tester, 'Lainnya');
      expect(warning(TaxWarning.transitionPeriod), findsOneWidget);
      expect(warning(TaxWarning.cooperativeTimeLimit), findsNothing);
    });

    testWidgets('Koperasi shows the time limit warning and year field', (
      tester,
    ) async {
      await pumpForm(tester);
      expect(yearField(), findsNothing);

      await chooseType(tester, 'Koperasi');
      expect(warning(TaxWarning.cooperativeTimeLimit), findsOneWidget);
      expect(yearField(), findsOneWidget);

      await chooseType(tester, 'Orang pribadi');
      expect(warning(TaxWarning.cooperativeTimeLimit), findsNothing);
      expect(yearField(), findsNothing);
    });

    testWidgets('free profession switch shows and hides its warning', (
      tester,
    ) async {
      await pumpForm(tester);
      expect(warning(TaxWarning.freeProfession), findsNothing);

      await toggleFreeProfession(tester);
      expect(warning(TaxWarning.freeProfession), findsOneWidget);

      await toggleFreeProfession(tester);
      expect(warning(TaxWarning.freeProfession), findsNothing);
    });

    testWidgets('type and free profession warnings appear together', (
      tester,
    ) async {
      await pumpForm(tester);
      await chooseType(tester, 'Lainnya');
      await toggleFreeProfession(tester);
      expect(warning(TaxWarning.transitionPeriod), findsOneWidget);
      expect(warning(TaxWarning.freeProfession), findsOneWidget);
    });
  });

  group('cooperative registration year', () {
    Future<void> fillCooperative(WidgetTester tester, String year) async {
      await tester.enterText(nameField(), 'Koperasi Maju');
      await chooseType(tester, 'Koperasi');
      await tester.enterText(yearField(), year);
      await tester.pump();
    }

    testWidgets('is optional', (tester) async {
      await pumpForm(tester);
      await fillCooperative(tester, '');
      expect(isEnabled(tester), isTrue);
    });

    testWidgets('accepts digits only', (tester) async {
      await pumpForm(tester);
      await fillCooperative(tester, '20a2');
      expect(tester.widget<TextField>(yearField()).controller!.text, '202');
    });

    testWidgets('rejects incomplete and future years', (tester) async {
      await pumpForm(tester);
      const error = 'Isi tahun 4 digit, paling lambat 2026';

      await fillCooperative(tester, '202');
      expect(find.text(error), findsOneWidget);
      expect(isEnabled(tester), isFalse);

      await tester.enterText(yearField(), '2027');
      await tester.pump();
      expect(find.text(error), findsOneWidget);
      expect(isEnabled(tester), isFalse);

      await tester.enterText(yearField(), '2026');
      await tester.pump();
      expect(find.text(error), findsNothing);
      expect(isEnabled(tester), isTrue);
    });

    test('validateRegisteredYear', () {
      expect(validateRegisteredYear('', currentYear: 2026), isNull);
      expect(validateRegisteredYear('2024', currentYear: 2026), isNull);
      expect(validateRegisteredYear('2026', currentYear: 2026), isNull);
      expect(validateRegisteredYear('2027', currentYear: 2026), isNotNull);
      expect(validateRegisteredYear('24', currentYear: 2026), isNotNull);
    });
  });

  group('submit', () {
    testWidgets('passes the trimmed profile to onSubmit', (tester) async {
      BusinessProfile? submitted;
      await pumpForm(tester, onSubmit: (p) async => submitted = p);

      await tester.enterText(nameField(), '  Koperasi Maju  ');
      await chooseType(tester, 'Koperasi');
      await tester.enterText(yearField(), '2024');
      await toggleFreeProfession(tester);
      await tester.tap(button('Lanjut'));
      await tester.pump();

      expect(
        submitted,
        const BusinessProfile(
          businessName: 'Koperasi Maju',
          taxpayerType: TaxpayerType.cooperative,
          isFreeProfession: true,
          cooperativeRegisteredYear: 2024,
        ),
      );
    });

    testWidgets('drops the year after switching away from Koperasi', (
      tester,
    ) async {
      BusinessProfile? submitted;
      await pumpForm(tester, onSubmit: (p) async => submitted = p);

      await tester.enterText(nameField(), 'Usaha');
      await chooseType(tester, 'Koperasi');
      await tester.enterText(yearField(), '2024');
      await chooseType(tester, 'Orang pribadi');
      await tester.tap(button('Lanjut'));
      await tester.pump();

      expect(submitted!.taxpayerType, TaxpayerType.individual);
      expect(submitted!.cooperativeRegisteredYear, isNull);
    });

    testWidgets('disables the button while saving', (tester) async {
      final saving = Completer<void>();
      await pumpForm(tester, onSubmit: (_) => saving.future);

      await tester.enterText(nameField(), 'Warung');
      await chooseType(tester, 'Orang pribadi');
      await tester.tap(button('Lanjut'));
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );

      saving.complete();
      await tester.pumpAndSettle();
      expect(isEnabled(tester), isTrue);
    });

    testWidgets('shows a message when saving fails', (tester) async {
      await pumpForm(tester, onSubmit: (_) async => throw Exception('disk'));

      await tester.enterText(nameField(), 'Warung');
      await chooseType(tester, 'Orang pribadi');
      await tester.tap(button('Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('Profil gagal disimpan. Coba lagi.'), findsOneWidget);
      expect(isEnabled(tester), isTrue);
    });
  });

  testWidgets('edit mode starts with the saved profile', (tester) async {
    await pumpForm(
      tester,
      submitLabel: 'Simpan',
      initialProfile: const BusinessProfile(
        businessName: 'Koperasi Maju',
        taxpayerType: TaxpayerType.cooperative,
        isFreeProfession: true,
        cooperativeRegisteredYear: 2023,
      ),
    );

    expect(
      tester.widget<TextField>(nameField()).controller!.text,
      'Koperasi Maju',
    );
    expect(tester.widget<TextField>(yearField()).controller!.text, '2023');
    expect(
      tester
          .widget<RadioGroup<TaxpayerType>>(
            find.byType(RadioGroup<TaxpayerType>),
          )
          .groupValue,
      TaxpayerType.cooperative,
    );
    expect(warning(TaxWarning.cooperativeTimeLimit), findsOneWidget);
    expect(warning(TaxWarning.freeProfession), findsOneWidget);
    expect(isEnabled(tester, 'Simpan'), isTrue);
  });
}
