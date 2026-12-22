import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paths.dart';
import '../compare/comparison_repository.dart';
import '../compare/comparison_result.dart';
import 'date_format.dart';

/// Historial local de comparaciones (solo lee la base, sin red).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final hasItems = history.maybeWhen(
      data: (items) => items.isNotEmpty,
      orElse: () => false,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        actions: [
          if (hasItems)
            IconButton(
              key: const Key('history_delete_all'),
              tooltip: 'Borrar todo el historial',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _confirmDeleteAll(context, ref),
            ),
        ],
      ),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'No pudimos leer el historial.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(historyProvider),
                  child: const Text('Reintentar'),
                ),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Volver'),
                ),
              ],
            ),
          ),
        ),
        data: (items) => items.isEmpty
            ? const _EmptyHistory()
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) => _HistoryTile(item: items[i]),
              ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.history, size: 56),
            const SizedBox(height: 12),
            Text(
              'Todavía no hiciste comparaciones',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Cuando compares dos productos, vas a ver acá el resultado.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}

String winnerText(HistoryItem i) => switch (i.winner) {
  Winner.a => 'Ganó A: ${i.nameA}',
  Winner.b => 'Ganó B: ${i.nameB}',
  Winner.tie => 'Empate',
  null => 'Resultado desconocido',
};

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.item});

  final HistoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = item.providerType?.label ?? 'Proveedor desconocido';
    return Dismissible(
      key: ValueKey('history_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) =>
          ref.read(comparisonRepositoryProvider).delete(item.id),
      child: ListTile(
        key: Key('history_item_${item.id}'),
        isThreeLine: true,
        title: Text('${item.nameA} vs ${item.nameB}'),
        subtitle: Text(
          '${formatDateTime(item.createdAt)}\n'
          '${winnerText(item)}\n'
          'Perfil: ${item.profile?.label ?? '-'} · $provider · ${item.model}',
        ),
        trailing: IconButton(
          key: Key('history_delete_${item.id}'),
          tooltip: 'Borrar',
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            if (await _confirmDelete(context) && context.mounted) {
              await ref.read(comparisonRepositoryProvider).delete(item.id);
            }
          },
        ),
        onTap: () => context.push('$historyPath/${item.id}'),
      ),
    );
  }
}

Future<bool> _confirmDelete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Borrar comparación'),
      content: const Text('Se va a borrar esta comparación del historial.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('confirm_delete'),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Borrar'),
        ),
      ],
    ),
  );
  return ok == true;
}

Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Borrar todo el historial'),
      content: const Text(
        'Se van a borrar todas las comparaciones guardadas. '
        'No se puede deshacer.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('confirm_delete_all'),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Borrar todo'),
        ),
      ],
    ),
  );
  if (ok == true) await ref.read(comparisonRepositoryProvider).deleteAll();
}
