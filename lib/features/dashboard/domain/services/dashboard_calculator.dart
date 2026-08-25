import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/apostas/domain/catalogs/estrategias_catalogo.dart';

class DashboardCalculator {
  const DashboardCalculator();

  double resultadoTotal(Iterable<Aposta> apostas) =>
      apostas.fold(0, (total, aposta) => total + aposta.resultadoLiquido);

  double bancaAtual(double bancaInicial, Iterable<Aposta> apostas) =>
      bancaInicial + resultadoTotal(apostas);

  double percentual(double resultado, double bancaInicial) =>
      bancaInicial == 0 ? 0 : resultado / bancaInicial * 100;

  double taxaAcerto(Iterable<Aposta> apostas) {
    final greens = apostas
        .where((a) => a.resultado == ResultadoAposta.green)
        .length;
    final reds = apostas
        .where((a) => a.resultado == ResultadoAposta.red)
        .length;
    return greens + reds == 0 ? 0 : greens / (greens + reds) * 100;
  }

  Map<DateTime, List<Aposta>> agruparPorDia(Iterable<Aposta> apostas) {
    final grupos = <DateTime, List<Aposta>>{};
    for (final aposta in apostas.where((a) => a.finalizada)) {
      final dia = DateTime(
        aposta.data.year,
        aposta.data.month,
        aposta.data.day,
      );
      grupos.putIfAbsent(dia, () => []).add(aposta);
    }
    return grupos;
  }

  double bancaNoInicioDoDia(
    DateTime dia,
    double inicial,
    Iterable<Aposta> apostas,
  ) {
    return inicial +
        resultadoTotal(
          apostas.where((a) => a.finalizada && a.data.isBefore(dia)),
        );
  }

  double bancaNoInicioDoMes(
    DateTime mes,
    double inicial,
    Iterable<Aposta> apostas,
  ) => bancaNoInicioDoDia(DateTime(mes.year, mes.month), inicial, apostas);

  Map<String, EstatisticaEstrategia> porEstrategia(Iterable<Aposta> apostas) {
    final grupos = <String, List<Aposta>>{};
    for (final aposta in apostas.where((a) => a.finalizada)) {
      final codigo = EstrategiasCatalogo.codigoDe(aposta.estrategia);
      if (codigo == null) continue;
      grupos.putIfAbsent(codigo, () => []).add(aposta);
    }
    final resultado = <String, EstatisticaEstrategia>{};
    for (final entry in grupos.entries) {
      final lista = entry.value;
      final liquido = resultadoTotal(lista);
      final banca = lista
          .map((a) => a.bancaAnterior)
          .reduce((a, b) => a < b ? a : b);
      resultado[entry.key] = EstatisticaEstrategia(
        quantidade: lista.length,
        greens: lista.where((a) => a.resultado == ResultadoAposta.green).length,
        reds: lista.where((a) => a.resultado == ResultadoAposta.red).length,
        taxaAcerto: taxaAcerto(lista),
        resultado: liquido,
        percentual: percentual(liquido, banca),
      );
    }
    return resultado;
  }
}

class EstatisticaEstrategia {
  const EstatisticaEstrategia({
    required this.quantidade,
    required this.greens,
    required this.reds,
    required this.taxaAcerto,
    required this.resultado,
    required this.percentual,
  });
  final int quantidade;
  final int greens;
  final int reds;
  final double taxaAcerto;
  final double resultado;
  final double percentual;
}
