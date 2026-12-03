import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/features/settings/key_mask.dart';

void main() {
  test('muestra los últimos 4 caracteres', () {
    expect(maskApiKey('sk-1234567890abcd'), '••••••abcd');
  });
  test('con 8 caracteres ya muestra los últimos 4', () {
    expect(maskApiKey('12345678'), '••••••5678');
  });
  test('menos de 8 caracteres se enmascara completa', () {
    expect(maskApiKey('abc1234'), '•••••••');
    expect(maskApiKey(''), '');
  });
}
