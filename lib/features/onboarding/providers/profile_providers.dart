import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/business_profile.dart';

/// The saved business profile, or null before onboarding is done.
/// Updates whenever the profile is saved.
final currentProfileProvider = StreamProvider<BusinessProfile?>(
  (ref) => ref.watch(profileRepositoryProvider).watch(),
);
