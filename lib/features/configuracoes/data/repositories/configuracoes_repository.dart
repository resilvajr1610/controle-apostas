import 'package:apostas/core/database/local_database.dart';
import 'package:apostas/features/configuracoes/domain/models/configuracao.dart';
import 'package:idb_shim/idb.dart';

abstract interface class ConfiguracoesRepository {
  Future<void> criar(Configuracao configuracao);
  Future<Configuracao?> buscar();
  Future<void> atualizar(Configuracao configuracao);
  Future<void> excluir();
}

class IndexedDbConfiguracoesRepository implements ConfiguracoesRepository {
  IndexedDbConfiguracoesRepository({Database? database})
    : _database = database ?? LocalDatabase.instance.database;

  static const String _registroId = 'principal';
  final Database _database;

  @override
  Future<void> criar(Configuracao configuracao) async {
    final transaction = _database.transaction(
      LocalDatabase.configuracaoStore,
      idbModeReadWrite,
    );
    await transaction
        .objectStore(LocalDatabase.configuracaoStore)
        .add(configuracao.toMap(), _registroId);
    await transaction.completed;
  }

  @override
  Future<Configuracao?> buscar() async {
    final transaction = _database.transaction(
      LocalDatabase.configuracaoStore,
      idbModeReadOnly,
    );
    final value = await transaction
        .objectStore(LocalDatabase.configuracaoStore)
        .getObject(_registroId);
    await transaction.completed;
    return value == null ? null : Configuracao.fromMap(_asMap(value));
  }

  @override
  Future<void> atualizar(Configuracao configuracao) async {
    final transaction = _database.transaction(
      LocalDatabase.configuracaoStore,
      idbModeReadWrite,
    );
    await transaction
        .objectStore(LocalDatabase.configuracaoStore)
        .put(configuracao.toMap(), _registroId);
    await transaction.completed;
  }

  @override
  Future<void> excluir() async {
    final transaction = _database.transaction(
      LocalDatabase.configuracaoStore,
      idbModeReadWrite,
    );
    await transaction
        .objectStore(LocalDatabase.configuracaoStore)
        .delete(_registroId);
    await transaction.completed;
  }
}

Map<String, Object?> _asMap(Object value) =>
    Map<String, Object?>.from(value as Map);
