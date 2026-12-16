import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../onboarding/providers/profile_providers.dart';
import '../../onboarding/taxpayer_type_labels.dart';

/// Settings tab. Reminders, backup, and About arrive in stages 7, 9, and 10.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: const Text('Profil usaha'),
            subtitle: profile == null
                ? null
                : Text(
                    '${profile.businessName} · '
                    '${taxpayerTypeLabel(profile.taxpayerType)}',
                  ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.profileEdit),
          ),
        ],
      ),
    );
  }
}
