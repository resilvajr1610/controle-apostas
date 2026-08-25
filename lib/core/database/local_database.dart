import 'package:idb_shim/idb_browser.dart';

/// Ponto único de acesso ao IndexedDB do navegador.
class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();
  static const String databaseName = 'controle_apostas';
  static const int databaseVersion = 2;
  static const String apostasStore = 'apostas';
  static const String anotacoesStore = 'anotacoes';
  static const String configuracaoStore = 'configuracao';

  Database? _database;

  Database get database {
    final value = _database;
    if (value == null) throw StateError('O banco local não foi inicializado.');
    return value;
  }

  Future<Database> open() async {
    return _database ??= await idbFactoryBrowser.open(
      databaseName,
      version: databaseVersion,
      onUpgradeNeeded: _onUpgradeNeeded,
    );
  }

  void _onUpgradeNeeded(VersionChangeEvent event) {
    final database = event.database;
    if (!database.objectStoreNames.contains(apostasStore)) {
      database.createObjectStore(apostasStore, keyPath: 'id');
    }
    if (!database.objectStoreNames.contains(anotacoesStore)) {
      database.createObjectStore(anotacoesStore, keyPath: 'id');
    }
    if (!database.objectStoreNames.contains(configuracaoStore)) {
      database.createObjectStore(configuracaoStore);
    }
  }
}
