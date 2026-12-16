import 'dart:async';

import 'package:omzetku/domain/models/business_profile.dart';
import 'package:omzetku/domain/repositories/profile_repository.dart';

/// In-memory [ProfileRepository] for widget tests.
///
/// With [startPending], `watch()` emits nothing until [emit] is called, which
/// simulates a slow database read at app start.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({BusinessProfile? initial, this.startPending = false})
    : _profile = initial;

  final bool startPending;
  final StreamController<BusinessProfile?> _changes =
      StreamController<BusinessProfile?>.broadcast();
  BusinessProfile? _profile;

  /// Profiles passed to [save], in order.
  final List<BusinessProfile> saved = [];

  @override
  Future<BusinessProfile?> get() async => _profile;

  @override
  Stream<BusinessProfile?> watch() async* {
    if (!startPending) yield _profile;
    yield* _changes.stream;
  }

  @override
  Future<void> save(BusinessProfile profile) async {
    saved.add(profile);
    emit(profile);
  }

  /// Pushes a new value to every `watch()` listener.
  void emit(BusinessProfile? profile) {
    _profile = profile;
    _changes.add(profile);
  }
}
