import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/profile_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/repositories/tax_payment_repository.dart';
import '../domain/repositories/transaction_repository.dart';
import 'database/app_database.dart';
import 'repositories/drift_profile_repository.dart';
import 'repositories/drift_settings_repository.dart';
import 'repositories/drift_tax_payment_repository.dart';
import 'repositories/drift_transaction_repository.dart';

/// The app database. Override in tests with an in-memory [AppDatabase].
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => DriftTransactionRepository(ref.watch(appDatabaseProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => DriftProfileRepository(ref.watch(appDatabaseProvider)),
);

final taxPaymentRepositoryProvider = Provider<TaxPaymentRepository>(
  (ref) => DriftTaxPaymentRepository(ref.watch(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider)),
);
