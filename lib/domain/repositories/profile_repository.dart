import '../models/business_profile.dart';

/// Storage for the single business profile.
abstract class ProfileRepository {
  /// The saved profile, or null before onboarding is done.
  Future<BusinessProfile?> get();

  /// Same as [get], re-emitted whenever the profile changes.
  Stream<BusinessProfile?> watch();

  /// Creates or replaces the profile.
  ///
  /// Throws [ArgumentError] when the business name is empty. The cooperative
  /// registration year is only kept for cooperatives.
  Future<void> save(BusinessProfile profile);
}
