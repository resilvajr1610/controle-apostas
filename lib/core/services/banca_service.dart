import 'package:apostas/features/apostas/data/repositories/apostas_repository.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/configuracoes/data/repositories/configuracoes_repository.dart';

class BancaService {
  BancaService(this._apostasRepository, this._configuracoesRepository);

  final ApostasRepository _apostasRepository;
  final ConfiguracoesRepository _configuracoesRepository;

  Future<List<Aposta>> recalcular() async {
    final configuracao = await _configuracoesRepository.buscar();
    var banca = configuracao?.bancaInicial ?? 0;
    final apostas = await _apostasRepository.listar()
      ..sort(_compararCronologicamente);
    final recalculadas = <Aposta>[];

    for (final aposta in apostas) {
      final anterior = banca;
      final liquido = aposta.resultadoLiquido;
      if (aposta.finalizada) banca += liquido;
      final atualizada = aposta.copyWith(
        bancaAnterior: anterior,
        bancaPosterior: banca,
        percentualStake: anterior == 0 ? 0 : aposta.stake / anterior * 100,
        percentualResultado: anterior == 0 ? 0 : liquido / anterior * 100,
      );
      await _apostasRepository.atualizar(atualizada);
      recalculadas.add(atualizada);
    }
    return recalculadas;
  }

  static int _compararCronologicamente(Aposta a, Aposta b) {
    final porData = a.data.compareTo(b.data);
    if (porData != 0) return porData;
    final porCriacao = a.criadoEm.compareTo(b.criadoEm);
    return porCriacao != 0 ? porCriacao : a.id.compareTo(b.id);
  }
}
