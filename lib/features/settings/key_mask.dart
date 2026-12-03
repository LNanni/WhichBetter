/// Enmascara la key: "••••••abcd" (últimos 4); si tiene menos de 8
/// caracteres, se enmascara completa.
String maskApiKey(String key) {
  if (key.length < 8) return '•' * key.length;
  return '••••••${key.substring(key.length - 4)}';
}
