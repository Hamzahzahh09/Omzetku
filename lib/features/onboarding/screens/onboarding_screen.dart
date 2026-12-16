import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../data/providers.dart';
import '../widgets/profile_form.dart';

/// First-run screen. After saving, the router moves on to Beranda by itself
/// because the profile stream changes.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ProfileForm(
          submitLabel: 'Lanjut',
          onSubmit: (profile) =>
              ref.read(profileRepositoryProvider).save(profile),
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat datang di $appName',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Isi profil usaha untuk mulai mencatat omzet dan menghitung '
                'PPh final. Data hanya disimpan di HP ini, tanpa NPWP atau NIK.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
