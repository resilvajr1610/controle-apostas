import 'package:apostas/features/apostas/domain/catalogs/estrategias_catalogo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contém somente o catálogo oficial', () {
    expect(EstrategiasCatalogo.todas.map((item) => item.nome).toList(), [
      'LAY 0X0',
      'LAY 0X1',
      'LAY 0X2',
      'LAY 1X0',
      'LAY 1X1',
      'LAY 1X2',
      'LAY 2X3',
      'LAY 2X1',
      'LAY 2X0',
      'LAY 2X2',
      'LAY 3X0',
      'LAY 3X2',
      'LAY 3X3',
    ]);
    expect(EstrategiasCatalogo.buscar('L'), isNull);
    expect(EstrategiasCatalogo.buscar('LAY 0X3'), isNull);
  });

  test('resolve código e nome de apresentação', () {
    expect(EstrategiasCatalogo.codigoDe('LAY 1X0'), 'LAY_1X0');
    expect(EstrategiasCatalogo.nomeDe('LAY_1X0'), 'LAY 1X0');
  });

  test('normaliza espaços e diferenças de caixa', () {
    expect(EstrategiasCatalogo.codigoDe('  lay   3x3 '), 'LAY_3X3');
  });

  test('preserva estratégia legada desconhecida', () {
    expect(
      EstrategiasCatalogo.codigoOuLegado('Estratégia antiga'),
      'Estratégia antiga',
    );
  });
}
