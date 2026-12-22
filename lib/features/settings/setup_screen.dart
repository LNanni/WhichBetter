import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../ai/ai_provider.dart';
import '../../ai/ai_provider_factory.dart';
import 'cost_notice.dart';
import 'settings_providers.dart';

/// Formulario de configuración del proveedor (alta y reemplazo de key).
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key, this.editing = false});

  final bool editing;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late AIProviderType _type;
  late final TextEditingController _model;
  late final TextEditingController _baseUrl;
  final _apiKey = TextEditingController();
  bool _validating = false;
  KeyValidationResult? _failure;
  ProviderConfig? _pending;

  @override
  void initState() {
    super.initState();
    final current = widget.editing ? ref.read(settingsProvider).config : null;
    _type = current?.type ?? AIProviderType.openai;
    _model = TextEditingController(text: current?.model ?? _type.defaultModel);
    _baseUrl = TextEditingController(text: current?.baseUrl ?? '');
  }

  @override
  void dispose() {
    _model.dispose();
    _baseUrl.dispose();
    _apiKey.dispose();
    super.dispose();
  }

  ProviderConfig _buildConfig() => ProviderConfig(
    type: _type,
    model: _model.text.trim(),
    baseUrl: _type.needsBaseUrl ? _baseUrl.text.trim() : null,
    apiKey: _apiKey.text.trim().isEmpty ? null : _apiKey.text.trim(),
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final config = _buildConfig();
    setState(() {
      _validating = true;
      _failure = null;
    });
    final provider = createAIProvider(config, dio: ref.read(aiDioProvider));
    KeyValidationResult result;
    try {
      result = await provider.validateKey();
    } catch (_) {
      result = const KeyValidationResult(KeyValidationStatus.unexpected);
    }
    if (!mounted) return;
    if (result.isValid) {
      await _save(config);
    } else {
      setState(() {
        _validating = false;
        _failure = result;
        _pending = config;
      });
    }
  }

  Future<void> _save(ProviderConfig config) async {
    try {
      await ref.read(settingsProvider.notifier).saveConfig(config);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _validating = false;
        _pending = config;
        _failure = const KeyValidationResult(KeyValidationStatus.unexpected);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pudimos guardar la configuración. Probá de nuevo.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _validating = false);
    if (widget.editing) context.go('/settings');
    // En el alta, el redirect del router lleva al paso siguiente.
  }

  @override
  Widget build(BuildContext context) {
    final failure = _failure;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editing ? 'Reemplazar key' : 'Configurar proveedor de IA',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<AIProviderType>(
                key: const Key('provider_field'),
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Proveedor'),
                items: [
                  for (final t in AIProviderType.values)
                    DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                onChanged: _validating
                    ? null
                    : (t) {
                        if (t == null) return;
                        setState(() {
                          _type = t;
                          _model.text = t.defaultModel;
                          _failure = null;
                        });
                      },
              ),
              const SizedBox(height: 16),
              if (_type.needsBaseUrl) ...[
                TextFormField(
                  key: const Key('base_url_field'),
                  controller: _baseUrl,
                  enabled: !_validating,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL base',
                    hintText: 'https://openrouter.ai/api/v1',
                  ),
                  validator: (v) {
                    final uri = Uri.tryParse((v ?? '').trim());
                    if (uri == null ||
                        !(uri.isScheme('http') || uri.isScheme('https')) ||
                        uri.host.isEmpty) {
                      return 'Ingresá una URL válida (http o https)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                key: const Key('model_field'),
                controller: _model,
                enabled: !_validating,
                decoration: const InputDecoration(labelText: 'Modelo'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Ingresá el modelo' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('api_key_field'),
                controller: _apiKey,
                enabled: !_validating,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: _type.apiKeyRequired
                      ? 'API key'
                      : 'API key (opcional)',
                ),
                validator: (v) =>
                    _type.apiKeyRequired && (v ?? '').trim().isEmpty
                    ? 'Ingresá la API key'
                    : null,
              ),
              const SizedBox(height: 16),
              CostNotice(providerLabel: _type.label),
              const SizedBox(height: 24),
              if (_validating)
                const Center(child: CircularProgressIndicator())
              else
                FilledButton(onPressed: _submit, child: const Text('Guardar')),
              if (failure != null && !_validating) ...[
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          failure.message,
                          key: const Key('validation_error'),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Podés corregir los datos o guardar igual, '
                          'pero la app podría no funcionar.',
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => setState(() => _failure = null),
                              child: const Text('Corregir'),
                            ),
                            TextButton(
                              onPressed: () => _save(_pending!),
                              child: const Text('Guardar igual'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
