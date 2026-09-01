import 'dart:io';
import 'package:apostas/features/anotacoes/domain/models/anotacao.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/regras/domain/models/regra.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mapeamento de aposta usa snake_case e user da sessão', () {
    final agora = DateTime(2026, 8, 31, 23, 55);
    final aposta = Aposta(
      id: 'ignorado',
      data: agora,
      estrategia: 'LAY_0X2',
      odd: 2,
      stake: 10,
      percentualStake: 1,
      mandante: 'A',
      visitante: 'B',
      golsMandante: 1,
      golsVisitante: 0,
      competicao: 'Liga',
      resultado: ResultadoAposta.green,
      valorResultado: 10,
      taxa: .5,
      bancaAnterior: 1000,
      bancaPosterior: 1009.5,
      percentualResultado: .95,
      observacao: '',
      criadoEm: agora,
      atualizadoEm: agora,
    );
    final json = aposta.toJsonForInsert(userId: 'usuario-da-sessao');
    expect(json['user_id'], 'usuario-da-sessao');
    expect(json['percentual_stake'], 1);
    expect(json['resultado_liquido'], 9.5);
    expect(json, isNot(contains('id')));
    expect(json, isNot(contains('legacy_id')));
  });

  test('mapeamento de anotação não envia id legado', () {
    final agora = DateTime.now();
    final json = Anotacao(
      id: 'ignorado',
      categoria: 'TIME',
      time: 'A',
      observacao: 'x',
      criadoEm: agora,
      atualizadoEm: agora,
    ).toJsonForInsert(userId: 'sessao');
    expect(json['user_id'], 'sessao');
    expect(json, isNot(contains('id')));
    expect(json, isNot(contains('legacy_id')));
  });

  test('código-fonte não contém UUID fixo nem credenciais privilegiadas', () {
    final source = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    expect(
      RegExp(
        r'''user_id\s*=\s*['"][0-9a-f-]{36}''',
        caseSensitive: false,
      ).hasMatch(source),
      isFalse,
    );
    expect(source.contains('service_role'), isFalse);
    expect(source.contains('DATABASE_PASSWORD'), isFalse);
  });

  test('mapeamento de regra usa criado_por e não envia numeração', () {
    final json = Regra(
      id: 'ignorado',
      texto: 'ASSISTIR AO VIVO',
      ativo: true,
      ordem: 1,
      createdAt: DateTime(2026),
    ).toJsonForInsert(criadoPor: 'usuario-da-sessao');
    expect(json['texto'], 'ASSISTIR AO VIVO');
    expect(json['criado_por'], 'usuario-da-sessao');
    expect(json['ordem'], 1);
    expect(json, isNot(contains('id')));
    expect(json, isNot(contains('numero')));
  });
}
