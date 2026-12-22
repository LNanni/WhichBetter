import 'package:material_ui/material_ui.dart';

import '../../ai/ai_provider.dart';
import '../history/date_format.dart';
import 'comparison_result.dart';
import 'product.dart';
import 'prompt_builder.dart';

/// Vista del resultado de una comparación. La usan la pantalla de resultado
/// (comparación recién hecha) y el detalle del historial (guardada): no
/// depende del controller ni llama a la IA.
class ComparisonResultView extends StatelessWidget {
  const ComparisonResultView({
    super.key,
    required this.productA,
    required this.productB,
    required this.profileLabel,
    required this.pricesComparable,
    required this.result,
    required this.providerType,
    required this.model,
    this.createdAt,
    this.historySaved = true,
  });

  final Product productA;
  final Product productB;
  final String profileLabel;
  final bool pricesComparable;
  final ComparisonResult result;
  final AIProviderType providerType;
  final String model;

  /// Si viene, se muestra la fecha (detalle del historial).
  final DateTime? createdAt;

  /// false: se muestra un aviso no bloqueante de que no se guardó.
  final bool historySaved;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final theme = Theme.of(context);
    final headline = switch (r.winner) {
      Winner.a => 'Gana: ${productA.name} (Producto A)',
      Winner.b => 'Gana: ${productB.name} (Producto B)',
      Winner.tie => 'Empate',
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!historySaved)
          Card(
            key: const Key('history_save_failed'),
            color: theme.colorScheme.errorContainer,
            child: const ListTile(
              leading: Icon(Icons.warning_amber_outlined),
              title: Text('No se pudo guardar en el historial'),
            ),
          ),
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
        if (!pricesComparable)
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
        Text('Perfil usado: $profileLabel', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        _ProductCard(
          label: 'Producto A',
          product: productA,
          result: r.productA,
          winner: r.winner == Winner.a,
        ),
        _ProductCard(
          label: 'Producto B',
          product: productB,
          result: r.productB,
          winner: r.winner == Winner.b,
        ),
        const SizedBox(height: 8),
        Text(
          'Proveedor: ${providerType.label} · Modelo: $model',
          style: theme.textTheme.bodySmall,
        ),
        if (createdAt != null) ...[
          const SizedBox(height: 4),
          Text(
            'Fecha: ${formatDateTime(createdAt!)}',
            key: const Key('result_date'),
            style: theme.textTheme.bodySmall,
          ),
        ],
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
