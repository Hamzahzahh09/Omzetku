import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/providers.dart';
import '../../onboarding/providers/profile_providers.dart';
import '../../onboarding/widgets/profile_form.dart';

/// Settings > Profil usaha. Uses the same form as onboarding.
class ProfileEditScreen extends ConsumerWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil usaha')),
      body: SafeArea(
        child: profile == null
            ? const SizedBox.shrink()
            : ProfileForm(
                initialProfile: profile,
                submitLabel: 'Simpan',
                onSubmit: (updated) async {
                  await ref.read(profileRepositoryProvider).save(updated);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profil usaha disimpan')),
                  );
                  context.pop();
                },
              ),
      ),
    );
  }
}
