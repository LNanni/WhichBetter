import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paths.dart';
import '../settings/settings_providers.dart';
import 'comparison_controller.dart';
import 'product_form.dart';

class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key});

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  final _a = ProductFormModel();
  final _b = ProductFormModel();

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  void _compare() {
    if (ref.read(comparisonControllerProvider) is ComparisonLoading) return;
    final profile = ref.read(settingsProvider).profile;
    final va = _a.validate();
    final vb = _b.validate();
    if (!va.isValid || !vb.isValid || profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revisá los campos marcados')),
      );
      return;
    }
    ref
        .read(comparisonControllerProvider.notifier)
        .run(
          ComparisonRequest(profile: profile, a: va.product!, b: vb.product!),
        );
    context.push('/result');
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final comparing =
        ref.watch(comparisonControllerProvider) is ComparisonLoading;
    return Scaffold(
      appBar: AppBar(
        title: const Text('WhichBetter'),
        actions: [
          IconButton(
            key: const Key('open_history'),
            tooltip: 'Historial',
            icon: const Icon(Icons.history),
            onPressed: () => context.push(historyPath),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Perfil activo'),
                subtitle: Text(settings.profile?.label ?? '-'),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/settings'),
                    icon: const Icon(Icons.settings),
                    label: const Text('Ajustes'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/profile'),
                    icon: const Icon(Icons.tune),
                    label: const Text('Perfil'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ProductFormCard(id: 'a', title: 'Producto A', model: _a),
            const SizedBox(height: 8),
            ProductFormCard(id: 'b', title: 'Producto B', model: _b),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: comparing ? null : _compare,
              icon: const Icon(Icons.compare_arrows),
              label: const Text('Comparar'),
            ),
          ],
        ),
      ),
    );
  }
}
