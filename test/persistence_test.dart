import 'package:apostas/core/database/local_database.dart';
import 'package:apostas/features/anotacoes/data/repositories/anotacoes_repository.dart';
import 'package:apostas/features/anotacoes/domain/models/anotacao.dart';
import 'package:apostas/features/apostas/data/repositories/apostas_repository.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/configuracoes/data/repositories/configuracoes_repository.dart';
import 'package:apostas/features/configuracoes/domain/models/configuracao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idb_shim/idb_client_memory.dart';

void main() {
  late Database database;

  setUp(() async {
    database = await idbFactoryMemory.open(
      'teste-${DateTime.now().microsecondsSinceEpoch}',
      version: 1,
      onUpgradeNeeded: (event) {
        event.database.createObjectStore(
          LocalDatabase.apostasStore,
          keyPath: 'id',
        );
        event.database.createObjectStore(
          LocalDatabase.anotacoesStore,
          keyPath: 'id',
        );
        event.database.createObjectStore(LocalDatabase.configuracaoStore);
      },
    );
  });

  tearDown(() => database.close());

  test('CRUD de aposta', () async {
    final repository = IndexedDbApostasRepository(database: database);
    final criada = _aposta(resultado: ResultadoAposta.pendente);
    final atualizada = _aposta(resultado: ResultadoAposta.green);

    await repository.criar(criada);
    expect(
      (await repository.buscarPorId(criada.id))?.resultado,
      ResultadoAposta.pendente,
    );
    expect(await repository.listar(), hasLength(1));

    await repository.atualizar(atualizada);
    expect(
      (await repository.buscarPorId(criada.id))?.resultado,
      ResultadoAposta.green,
    );

    await repository.excluir(criada.id);
    expect(await repository.buscarPorId(criada.id), isNull);
  });

  test('migra nome legado de estratégia para código estável', () async {
    final repository = IndexedDbApostasRepository(database: database);
    await repository.criar(
      _aposta(resultado: ResultadoAposta.pendente, estrategia: '  lay 0x2 '),
    );

    final migrada = await repository.buscarPorId('aposta-1');
    expect(migrada?.estrategia, 'LAY_0X2');
  });

  test('CRUD de anotação', () async {
    final repository = IndexedDbAnotacoesRepository(database: database);
    final agora = DateTime.utc(2026, 1, 1);
    final criada = Anotacao(
      id: 'anotacao-1',
      categoria: 'Time',
      time: 'Clube',
      observacao: 'Inicial',
      criadoEm: agora,
      atualizadoEm: agora,
    );
    final atualizada = Anotacao(
      id: criada.id,
      categoria: criada.categoria,
      time: criada.time,
      observacao: 'Atualizada',
      criadoEm: criada.criadoEm,
      atualizadoEm: agora.add(const Duration(minutes: 1)),
    );

    await repository.criar(criada);
    expect(await repository.listar(), hasLength(1));
    await repository.atualizar(atualizada);
    expect((await repository.buscarPorId(criada.id))?.observacao, 'Atualizada');
    await repository.excluir(criada.id);
    expect(await repository.buscarPorId(criada.id), isNull);
  });

  test('CRUD da configuração única', () async {
    final repository = IndexedDbConfiguracoesRepository(database: database);

    await repository.criar(
      const Configuracao(bancaInicial: 1000, moeda: 'BRL'),
    );
    expect((await repository.buscar())?.bancaInicial, 1000);
    await repository.atualizar(
      const Configuracao(bancaInicial: 1500, moeda: 'BRL'),
    );
    expect((await repository.buscar())?.bancaInicial, 1500);
    await repository.excluir();
    expect(await repository.buscar(), isNull);
  });
}

Aposta _aposta({
  required ResultadoAposta resultado,
  String estrategia = 'Estratégia',
}) {
  final agora = DateTime.utc(2026, 1, 1);
  return Aposta(
    id: 'aposta-1',
    data: agora,
    estrategia: estrategia,
    odd: 2,
    stake: 10,
    percentualStake: 1,
    mandante: 'Mandante',
    visitante: 'Visitante',
    golsMandante: null,
    golsVisitante: null,
    competicao: 'Competição',
    resultado: resultado,
    valorResultado: resultado == ResultadoAposta.green ? 10 : null,
    taxa: 0,
    bancaAnterior: 1000,
    bancaPosterior: resultado == ResultadoAposta.green ? 1010 : null,
    percentualResultado: resultado == ResultadoAposta.green ? 1 : null,
    observacao: '',
    criadoEm: agora,
    atualizadoEm: agora,
  );
}
