import 'package:material_ui/material_ui.dart';

/// Aviso de costo (NFR-05): las comparaciones usan la cuenta de la persona.
class CostNotice extends StatelessWidget {
  const CostNotice({super.key, this.providerLabel});

  final String? providerLabel;

  @override
  Widget build(BuildContext context) {
    final generic =
        providerLabel == null || providerLabel == 'Compatible con OpenAI';
    final who = generic ? 'del proveedor' : 'de $providerLabel';
    return Row(
      key: const Key('cost_notice'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Cada comparación usa tu cuenta $who y puede tener costo. '
            'Te sugerimos configurar un límite de gasto en tu proveedor.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
