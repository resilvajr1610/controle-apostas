import 'package:apostas/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aplicativo pode ser construído', () {
    expect(const ApostasApp(), isA<ApostasApp>());
  });
}
