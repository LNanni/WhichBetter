import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../ai/ai_provider.dart';
import 'comparison_controller.dart';
import 'comparison_result.dart';
import 'product.dart';
import 'prompt_builder.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(comparisonControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: switch (state) {
        ComparisonIdle() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No hay una comparación en curso'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
        ComparisonLoading() => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Comparando…'),
            ],
          ),
        ),
        ComparisonFailure(:final error) => _ErrorView(error: error),
        ComparisonSuccess(:final outcome) => _ResultView(outcome: outcome),
      },
    );
  }
}

class _ErrorView extends ConsumerWidget {
  const _ErrorView({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuth = error is AIAuthException;
    final message = error is AIException
        ? (error as AIException).message
        : 'Ocurrió un error inesperado al comparar';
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
            Text(message, textAlign: TextAlign.center),
            if (isAuth) ...[
              const SizedBox(height: 8),
              const Text(
                'Revisá tu key en Ajustes.',
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () => context.push('/settings'),
                child: const Text('Ir a Ajustes'),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(comparisonControllerProvider.notifier).retry(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({required this.outcome});

  final ComparisonOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final r = outcome.result;
    final req = outcome.request;
    final theme = Theme.of(context);
    final headline = switch (r.winner) {
      Winner.a => 'Gana: ${req.a.name} (Producto A)',
      Winner.b => 'Gana: ${req.b.name} (Producto B)',
      Winner.tie => 'Empate',
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  r.winner == Winner.tie ? Icons.balance : Icons.emoji_events,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    headline,
                    key: const Key('winner_headline'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!req.pricesComparable)
          Card(
            color: theme.colorScheme.tertiaryContainer,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text(unitMismatchNotice),
            ),
          ),
        const SizedBox(height: 8),
        Text(r.summary, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),
        Text('Perfil usado: ${r.profile}', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        _ProductCard(
          label: 'Producto A',
          product: req.a,
          result: r.productA,
          winner: r.winner == Winner.a,
        ),
        _ProductCard(
          label: 'Producto B',
          product: req.b,
          result: r.productB,
          winner: r.winner == Winner.b,
        ),
        const SizedBox(height: 8),
        Text(
          'Proveedor: ${outcome.providerType.label} · Modelo: ${outcome.model}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        // Siempre generado por la app, aunque la IA no lo envíe (NFR-07).
        Text(
          medicalDisclaimer,
          key: const Key('disclaimer'),
          style: theme.textTheme.bodySmall?.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.label,
    required this.product,
    required this.result,
    required this.winner,
  });

  final String label;
  final Product product;
  final ProductResult result;
  final bool winner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = result.priceArsPerUnit ?? product.priceArs;
    return Card(
      shape: winner
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.primary, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label: ${product.name}', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Puntaje: ${result.score.round()}/100'),
            Text(
              'Precio: \$ ${price.toStringAsFixed(2)} ${product.unit.priceLabel}',
            ),
            if (result.pros.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('A favor', style: theme.textTheme.titleSmall),
              for (final p in result.pros) Text('+ $p'),
            ],
            if (result.cons.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('En contra', style: theme.textTheme.titleSmall),
              for (final c in result.cons) Text('- $c'),
            ],
          ],
        ),
      ),
    );
  }
}
