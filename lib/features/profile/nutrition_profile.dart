enum NutritionProfile {
  balanced(
    'Balanceado',
    'Equilibrio general entre nutrientes, sin priorizar uno solo.',
  ),
  lowSugar(
    'Bajo en azúcares',
    'Prioriza el producto con menos azúcares añadidos.',
  ),
  lowSodium('Bajo en sodio', 'Prioriza el producto con menos sal y sodio.'),
  highProtein(
    'Alto en proteína',
    'Prioriza el producto con más proteína por porción.',
  ),
  lowFat(
    'Bajo en grasas',
    'Prioriza el producto con menos grasas, en especial saturadas.',
  ),
  lowestPrice('Menor precio', 'Prioriza el producto más barato por cantidad.');

  const NutritionProfile(this.label, this.description);

  final String label;
  final String description;

  static NutritionProfile? fromName(String? name) {
    for (final p in values) {
      if (p.name == name) return p;
    }
    return null;
  }
}
