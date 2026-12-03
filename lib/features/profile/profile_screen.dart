import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../settings/settings_providers.dart';
import 'nutrition_profile.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(settingsProvider).profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Elegí tu perfil')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final p in NutritionProfile.values)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                key: Key('profile_${p.name}'),
                title: Text(p.label),
                subtitle: Text(p.description),
                trailing: p == active
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () async {
                  await ref.read(settingsProvider.notifier).setProfile(p);
                  if (context.mounted) context.go('/');
                },
              ),
            ),
        ],
      ),
    );
  }
}
