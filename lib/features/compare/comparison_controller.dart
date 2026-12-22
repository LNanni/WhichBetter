import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/ai_provider.dart';
import '../../ai/ai_provider_factory.dart';
import '../profile/nutrition_profile.dart';
import '../settings/settings_providers.dart';
import 'comparison_repository.dart';
import 'comparison_result.dart';
import 'comparison_service.dart';
import 'product.dart';
import 'prompt_builder.dart';

class ComparisonRequest {
  const ComparisonRequest({
    required this.profile,
    required this.a,
    required this.b,
  });

  final NutritionProfile profile;
  final Product a;
  final Product b;

  bool get pricesComparable => unitsComparable(a, b);
}

class ComparisonOutcome {
  const ComparisonOutcome({
    required this.request,
    required this.result,
    required this.providerType,
    required this.model,
    this.historySaved = true,
  });

  final ComparisonRequest request;
  final ComparisonResult result;
  final AIProviderType providerType;
  final String model;

  /// false si no se pudo guardar en el historial (el resultado igual vale).
  final bool historySaved;
}

sealed class ComparisonState {
  const ComparisonState();
}

class ComparisonIdle extends ComparisonState {
  const ComparisonIdle();
}

class ComparisonLoading extends ComparisonState {
  const ComparisonLoading();
}

class ComparisonSuccess extends ComparisonState {
  const ComparisonSuccess(this.outcome);

  final ComparisonOutcome outcome;
}

class ComparisonFailure extends ComparisonState {
  const ComparisonFailure(this.error);

  final Object error;
}

/// Construye el proveedor a partir de la configuración guardada.
final aiProviderProvider = Provider<AIProvider?>((ref) {
  final config = ref.watch(settingsProvider.select((s) => s.config));
  if (config == null) return null;
  return createAIProvider(config, dio: ref.watch(aiDioProvider));
});

/// Guarda la comparación en curso: sobrevive a rotaciones y rebuilds, y no
/// se recalcula salvo con [run] o [retry].
class ComparisonController extends Notifier<ComparisonState> {
  ComparisonRequest? _last;
  int _token = 0;

  @override
  ComparisonState build() => const ComparisonIdle();

  Future<void> run(ComparisonRequest request) async {
    if (state is ComparisonLoading) return; // evita llamadas dobles a la IA
    _last = request;
    final token = ++_token;
    state = const ComparisonLoading();
    try {
      final provider = ref.read(aiProviderProvider);
      if (provider == null) {
        throw const AIAuthException('Falta configurar el proveedor de IA');
      }
      final result = await ComparisonService(provider)
          .compare(profile: request.profile, a: request.a, b: request.b);
      var historySaved = true;
      try {
        await ref
            .read(comparisonRepositoryProvider)
            .save(
              productA: request.a,
              productB: request.b,
              profile: request.profile,
              providerType: provider.type,
              model: provider.model,
              pricesComparable: request.pricesComparable,
              result: result,
            );
      } catch (_) {
        // Fallo al guardar el historial: no invalida la comparación.
        historySaved = false;
      }
      if (token != _token) return;
      state = ComparisonSuccess(
        ComparisonOutcome(
          request: request,
          result: result,
          providerType: provider.type,
          model: provider.model,
          historySaved: historySaved,
        ),
      );
    } catch (e) {
      if (token != _token) return;
      state = ComparisonFailure(e);
    }
  }

  Future<void> retry() async {
    final request = _last;
    if (request != null) await run(request);
  }
}

final comparisonControllerProvider =
    NotifierProvider<ComparisonController, ComparisonState>(
      ComparisonController.new,
    );
