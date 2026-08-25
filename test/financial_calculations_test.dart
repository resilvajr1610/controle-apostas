import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/dashboard/domain/services/dashboard_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calc = DashboardCalculator();
  final day1 = DateTime(2026, 8, 1);
  final bets = [
    _bet('1', day1, ResultadoAposta.green, 10, .5, 300, 'LAY_0X0'),
    _bet(
      '2',
      day1.add(const Duration(hours: 1)),
      ResultadoAposta.red,
      -20,
      0,
      309.5,
      'LAY_1X0',
    ),
    _bet(
      '3',
      DateTime(2026, 9, 1),
      ResultadoAposta.pendente,
      null,
      0,
      289.5,
      'LAY_0X0',
    ),
  ];

  test('resultado líquido desconta taxa uma única vez', () {
    expect(bets.first.resultadoLiquido, 9.5);
    expect(bets[1].resultadoLiquido, -20);
    expect(bets[2].resultadoLiquido, 0);
  });
  test('resultado e percentual diário usam banca inicial do dia', () {
    final daily = calc.resultadoTotal(calc.agruparPorDia(bets)[day1]!);
    expect(daily, -10.5);
    expect(calc.percentual(daily, 300), closeTo(-3.5, .0001));
  });
  test('resultado, banca inicial e final mensal', () {
    final august = bets.where((a) => a.data.month == 8);
    final start = calc.bancaNoInicioDoMes(DateTime(2026, 8), 300, bets);
    expect(start, 300);
    expect(calc.resultadoTotal(august), -10.5);
    expect(calc.bancaAtual(start, august), 289.5);
  });
  test('taxa de acerto ignora pendente e anulada', () {
    expect(calc.taxaAcerto(bets), 50);
  });
  test('agrupamento por estratégia mantém resultados', () {
    final result = calc.porEstrategia(bets);
    expect(result['LAY_0X0']!.resultado, 9.5);
    expect(result['LAY_1X0']!.resultado, -20);
  });
}

Aposta _bet(
  String id,
  DateTime date,
  ResultadoAposta result,
  double? value,
  double fee,
  double bank,
  String strategy,
) => Aposta(
  id: id,
  data: date,
  estrategia: strategy,
  odd: 2,
  stake: 100,
  percentualStake: 100 / bank * 100,
  mandante: 'M',
  visitante: 'V',
  golsMandante: null,
  golsVisitante: null,
  competicao: 'C',
  resultado: result,
  valorResultado: value,
  taxa: fee,
  bancaAnterior: bank,
  bancaPosterior: bank + ((value ?? 0) - fee),
  percentualResultado: 0,
  observacao: '',
  criadoEm: date,
  atualizadoEm: date,
);
