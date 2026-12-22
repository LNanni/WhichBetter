import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../compare/comparison_repository.dart';
import '../compare/result_view.dart';

/// Detalle de una comparación guardada: no vuelve a llamar a la IA.
class HistoryDetailScreen extends ConsumerWidget {
  const HistoryDetailScreen({super.key, required this.id});

  /// null si el id de la ruta no es un número.
  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Comparación guardada')),
      body: id == null
          ? const _DetailError()
          : ref
                .watch(savedComparisonProvider(id))
                .when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => _DetailError(
                    onRetry: () => ref.invalidate(savedComparisonProvider(id)),
                  ),
                  data: (c) => ComparisonResultView(
                    productA: c.productA,
                    productB: c.productB,
                    profileLabel: c.profile.label,
                    pricesComparable: c.pricesComparable,
                    result: c.result,
                    providerType: c.providerType,
                    model: c.model,
                    createdAt: c.createdAt,
                  ),
                ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            const Text(
              'No pudimos leer esta comparación. Puede que los datos '
              'guardados estén dañados. Podés borrarla desde el historial.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (onRetry != null)
              FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
