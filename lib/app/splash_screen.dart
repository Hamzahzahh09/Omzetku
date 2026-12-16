import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/onboarding/providers/profile_providers.dart';

/// Blank screen while the profile loads, so neither onboarding nor Beranda
/// flashes before the router knows where to go.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    return Scaffold(
      body: profile.hasError && !profile.hasValue
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Data usaha tidak bisa dibuka. Tutup aplikasi lalu buka lagi.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
