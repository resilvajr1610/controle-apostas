import 'dart:convert';
import 'package:apostas/core/services/banca_service.dart';
import 'package:apostas/features/anotacoes/data/repositories/anotacoes_repository.dart';
import 'package:apostas/features/anotacoes/domain/models/anotacao.dart';
import 'package:apostas/features/apostas/data/repositories/apostas_repository.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/apostas/domain/catalogs/estrategias_catalogo.dart';
import 'package:apostas/features/configuracoes/data/repositories/configuracoes_repository.dart';
import 'package:apostas/features/configuracoes/domain/models/configuracao.dart';

class BackupService {
  BackupService(this.apostas, this.anotacoes, this.configuracoes);
  final ApostasRepository apostas;
  final AnotacoesRepository anotacoes;
  final ConfiguracoesRepository configuracoes;

  Future<String> exportarJson() async =>
      const JsonEncoder.withIndent('  ').convert({
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'configuracoes': (await configuracoes.buscar())?.toMap(),
        'apostas': (await apostas.listar()).map((a) => a.toMap()).toList(),
        'anotacoes': (await anotacoes.listar()).map((a) => a.toMap()).toList(),
      });

  DadosBackup validar(String content) {
    final raw = jsonDecode(content);
    if (raw is! Map ||
        raw['version'] != 1 ||
        raw['apostas'] is! List ||
        raw['anotacoes'] is! List) {
      throw const FormatException('Estrutura ou versão de backup inválida.');
    }
    final configRaw = raw['configuracoes'];
    final config = configRaw == null
        ? null
        : Configuracao.fromMap(Map<String, Object?>.from(configRaw as Map));
    final bets = (raw['apostas'] as List)
        .map((v) => Aposta.fromMap(Map<String, Object?>.from(v as Map)))
        .toList();
    final notes = (raw['anotacoes'] as List)
        .map((v) => Anotacao.fromMap(Map<String, Object?>.from(v as Map)))
        .toList();
    return DadosBackup(config, bets, notes);
  }

  Future<void> substituir(DadosBackup dados) async {
    for (final a in await apostas.listar()) {
      await apostas.excluir(a.id);
    }
    for (final a in await anotacoes.listar()) {
      await anotacoes.excluir(a.id);
    }
    await configuracoes.excluir();
    if (dados.configuracao != null) {
      await configuracoes.atualizar(dados.configuracao!);
    }
    for (final a in dados.apostas) {
      await apostas.criar(a);
    }
    for (final a in dados.anotacoes) {
      await anotacoes.criar(a);
    }
    await BancaService(apostas, configuracoes).recalcular();
  }

  Future<void> apagarTudo() async =>
      substituir(const DadosBackup(null, [], []));

  Future<String> exportarCsv() async {
    final out = <String>[
      'data;estrategia;odd;stake;percentualStake;mandante;visitante;placar;competicao;resultado;valorResultado;taxa;resultadoLiquido;bancaAnterior;bancaPosterior;observacao',
    ];
    for (final a in await apostas.listar()) {
      final fields = <Object?>[
        a.data.toIso8601String(),
        EstrategiasCatalogo.nomeDe(a.estrategia),
        a.odd,
        a.stake,
        a.percentualStake,
        a.mandante,
        a.visitante,
        a.golsMandante == null ? '' : '${a.golsMandante} x ${a.golsVisitante}',
        a.competicao,
        a.resultado.valorPersistido,
        a.valorResultado,
        a.taxa,
        a.resultadoLiquido,
        a.bancaAnterior,
        a.bancaPosterior,
        a.observacao,
      ];
      out.add(
        fields
            .map((v) => '"${(v ?? '').toString().replaceAll('"', '""')}"')
            .join(';'),
      );
    }
    return '\ufeff${out.join('\r\n')}';
  }
}

class DadosBackup {
  const DadosBackup(this.configuracao, this.apostas, this.anotacoes);
  final Configuracao? configuracao;
  final List<Aposta> apostas;
  final List<Anotacao> anotacoes;
}
