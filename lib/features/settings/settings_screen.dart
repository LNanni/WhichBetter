import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'cost_notice.dart';
import 'key_mask.dart';
import 'settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(settingsProvider).config;
    final key = config?.apiKey;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Proveedor'),
            subtitle: Text(config?.type.label ?? '-'),
          ),
          if (config?.baseUrl != null)
            ListTile(
              title: const Text('URL base'),
              subtitle: Text(config!.baseUrl!),
            ),
          ListTile(
            title: const Text('Modelo'),
            subtitle: Text(config?.model ?? '-'),
          ),
          ListTile(
            title: const Text('API key'),
            subtitle: Text(
              key == null || key.isEmpty ? 'Sin key' : maskApiKey(key),
            ),
          ),
          const SizedBox(height: 8),
          CostNotice(providerLabel: config?.type.label),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push('/settings/edit'),
            icon: const Icon(Icons.edit),
            label: const Text('Reemplazar key'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _confirmDelete(context, ref),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Borrar key'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar key'),
        content: const Text(
          'Se eliminarán la key y la configuración del proveedor. '
          'Vas a tener que volver a configurar el proveedor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(settingsProvider.notifier).clearConfig();
    }
  }
}
