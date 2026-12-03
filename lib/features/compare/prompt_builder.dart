import 'dart:convert';

import '../profile/nutrition_profile.dart';
import 'product.dart';

class ComparisonPrompt {
  const ComparisonPrompt({required this.system, required this.user});

  final String system;
  final String user;
}

bool unitsComparable(Product a, Product b) => a.unit == b.unit;

const unitMismatchNotice =
    'Los precios no son comparables (kg vs litro): se comparó solo la '
    'información nutricional';

const medicalDisclaimer = 'No es consejo médico.';

ComparisonPrompt buildComparisonPrompt({
  required NutritionProfile profile,
  required Product a,
  required Product b,
}) {
  final comparable = unitsComparable(a, b);

  const unitRule =
      '\n\nREGLA DE UNIDADES DISTINTAS: los productos usan unidades distintas '
      '(uno se vende por kg y el otro por litro), por lo que los precios NO son '
      'comparables. Evaluá SOLO la información nutricional; no uses el precio '
      'para decidir el ganador ni los puntajes. En "price_ars_per_unit" informá '
      'igualmente el precio de cada producto en su unidad. Si el perfil es '
      '"Menor precio", indicá en el resumen que no hay precios comparables y '
      'usá el valor nutricional general para decidir.';

  final system =
      '''
Sos un asistente que compara dos productos alimenticios (Producto A y Producto B) según el perfil nutricional elegido por la persona usuaria.

Perfil elegido: ${profile.label}. ${profile.description}

Datos que recibirás:
- Los nutrientes están expresados por 100 g (productos en kg) o por 100 ml (productos en litro).
- Los precios están en pesos argentinos (ARS) por kg o por litro, según la unidad de cada producto.${comparable ? '' : unitRule}

Reglas:
- Elegí el ganador según el perfil. Si no hay diferencia relevante, usá "tie".
- No des consejo médico ni recomendaciones de salud personalizadas; limitate a comparar los datos recibidos.
- Escribí summary, pros y cons en español, de forma breve y concreta.
- Respondé SOLO con un objeto JSON válido, sin texto adicional ni bloques de código, con exactamente este esquema:
{"winner":"A"|"B"|"tie","profile":"${profile.label}","summary":"...","products":[{"id":"A","score":0-100,"price_ars_per_unit":number|null,"unit":"kg"|"l","pros":["..."],"cons":["..."]},{"id":"B","score":0-100,"price_ars_per_unit":number|null,"unit":"kg"|"l","pros":["..."],"cons":["..."]}],"disclaimer":"No es consejo médico."}'''
          .trim();

  final user = const JsonEncoder.withIndent('  ').convert({
    'prices_comparable': comparable,
    'products': [
      {'id': 'A', ...a.toJson()},
      {'id': 'B', ...b.toJson()},
    ],
  });

  return ComparisonPrompt(system: system, user: user);
}
