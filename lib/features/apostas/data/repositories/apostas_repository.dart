import 'package:apostas/core/database/local_database.dart';
import 'package:apostas/features/apostas/domain/catalogs/estrategias_catalogo.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:idb_shim/idb.dart';

abstract interface class ApostasRepository {
  Future<void> criar(Aposta aposta);
  Future<List<Aposta>> listar();
  Future<Aposta?> buscarPorId(String id);
  Future<void> atualizar(Aposta aposta);
  Future<void> excluir(String id);
}

class IndexedDbApostasRepository implements ApostasRepository {
  IndexedDbApostasRepository({Database? database})
    : _database = database ?? LocalDatabase.instance.database;

  final Database _database;

  @override
  Future<void> criar(Aposta aposta) async {
    final transaction = _database.transaction(
      LocalDatabase.apostasStore,
      idbModeReadWrite,
    );
    await transaction
        .objectStore(LocalDatabase.apostasStore)
        .add(aposta.toMap());
    await transaction.completed;
  }

  @override
  Future<List<Aposta>> listar() async {
    final transaction = _database.transaction(
      LocalDatabase.apostasStore,
      idbModeReadOnly,
    );
    final values = await transaction
        .objectStore(LocalDatabase.apostasStore)
        .getAll();
    await transaction.completed;
    final apostas = values
        .map((value) => Aposta.fromMap(_asMap(value)))
        .toList();
    await _migrarEstrategiasLegadas(apostas);
    return apostas;
  }

  @override
  Future<Aposta?> buscarPorId(String id) async {
    final transaction = _database.transaction(
      LocalDatabase.apostasStore,
      idbModeReadOnly,
    );
    final value = await transaction
        .objectStore(LocalDatabase.apostasStore)
        .getObject(id);
    await transaction.completed;
    if (value == null) return null;
    final aposta = Aposta.fromMap(_asMap(value));
    final apostas = [aposta];
    await _migrarEstrategiasLegadas(apostas);
    return apostas.single;
  }

  @override
  Future<void> atualizar(Aposta aposta) async {
    final transaction = _database.transaction(
      LocalDatabase.apostasStore,
      idbModeReadWrite,
    );
    await transaction
        .objectStore(LocalDatabase.apostasStore)
        .put(aposta.toMap());
    await transaction.completed;
  }

  @override
  Future<void> excluir(String id) async {
    final transaction = _database.transaction(
      LocalDatabase.apostasStore,
      idbModeReadWrite,
    );
    await transaction.objectStore(LocalDatabase.apostasStore).delete(id);
    await transaction.completed;
  }

  Future<void> _migrarEstrategiasLegadas(List<Aposta> apostas) async {
    for (var index = 0; index < apostas.length; index++) {
      final aposta = apostas[index];
      final codigo = EstrategiasCatalogo.codigoDe(aposta.estrategia);
      if (codigo == null || codigo == aposta.estrategia) continue;
      final migrada = aposta.copyWith(estrategia: codigo);
      await atualizar(migrada);
      apostas[index] = migrada;
    }
  }
}

Map<String, Object?> _asMap(Object value) =>
    Map<String, Object?>.from(value as Map);
