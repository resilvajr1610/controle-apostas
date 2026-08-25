import 'package:apostas/core/database/local_database.dart';
import 'package:apostas/features/anotacoes/domain/models/anotacao.dart';
import 'package:idb_shim/idb.dart';

abstract interface class AnotacoesRepository {
  Future<void> criar(Anotacao anotacao);
  Future<List<Anotacao>> listar();
  Future<Anotacao?> buscarPorId(String id);
  Future<void> atualizar(Anotacao anotacao);
  Future<void> excluir(String id);
}

class IndexedDbAnotacoesRepository implements AnotacoesRepository {
  IndexedDbAnotacoesRepository({Database? database})
    : _database = database ?? LocalDatabase.instance.database;

  final Database _database;

  @override
  Future<void> criar(Anotacao anotacao) async {
    final transaction = _database.transaction(
      LocalDatabase.anotacoesStore,
      idbModeReadWrite,
    );
    await transaction
        .objectStore(LocalDatabase.anotacoesStore)
        .add(anotacao.toMap());
    await transaction.completed;
  }

  @override
  Future<List<Anotacao>> listar() async {
    final transaction = _database.transaction(
      LocalDatabase.anotacoesStore,
      idbModeReadOnly,
    );
    final values = await transaction
        .objectStore(LocalDatabase.anotacoesStore)
        .getAll();
    await transaction.completed;
    return values.map((value) => Anotacao.fromMap(_asMap(value))).toList();
  }

  @override
  Future<Anotacao?> buscarPorId(String id) async {
    final transaction = _database.transaction(
      LocalDatabase.anotacoesStore,
      idbModeReadOnly,
    );
    final value = await transaction
        .objectStore(LocalDatabase.anotacoesStore)
        .getObject(id);
    await transaction.completed;
    return value == null ? null : Anotacao.fromMap(_asMap(value));
  }

  @override
  Future<void> atualizar(Anotacao anotacao) async {
    final transaction = _database.transaction(
      LocalDatabase.anotacoesStore,
      idbModeReadWrite,
    );
    await transaction
        .objectStore(LocalDatabase.anotacoesStore)
        .put(anotacao.toMap());
    await transaction.completed;
  }

  @override
  Future<void> excluir(String id) async {
    final transaction = _database.transaction(
      LocalDatabase.anotacoesStore,
      idbModeReadWrite,
    );
    await transaction.objectStore(LocalDatabase.anotacoesStore).delete(id);
    await transaction.completed;
  }
}

Map<String, Object?> _asMap(Object value) =>
    Map<String, Object?>.from(value as Map);
