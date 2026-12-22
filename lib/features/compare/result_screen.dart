import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../ai/ai_provider.dart';
import 'comparison_controller.dart';
import 'result_view.dart';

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
                onPressed: () => leaveResult(context),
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
        ComparisonSuccess(:final outcome) => ComparisonResultView(
          productA: outcome.request.a,
          productB: outcome.request.b,
          profileLabel: outcome.request.profile.label,
          pricesComparable: outcome.request.pricesComparable,
          result: outcome.result,
          providerType: outcome.providerType,
          model: outcome.model,
          historySaved: outcome.historySaved,
        ),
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
            TextButton(
              onPressed: () => leaveResult(context),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vuelve a la pantalla anterior sin perder los datos cargados.
void leaveResult(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}
