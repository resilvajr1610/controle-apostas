import 'package:apostas/features/configuracoes/domain/models/configuracao.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class ConfiguracoesRepository {
  Future<void> criar(Configuracao configuracao);
  Future<Configuracao?> buscar();
  Future<void> atualizar(Configuracao configuracao);
  Future<void> excluir();
}

class SupabaseConfiguracoesRepository implements ConfiguracoesRepository {
  SupabaseConfiguracoesRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;
  String get _userId =>
      _client.auth.currentUser?.id ??
      (throw StateError('Usuário não autenticado.'));
  @override
  Future<void> criar(Configuracao configuracao) => atualizar(configuracao);
  @override
  Future<Configuracao?> buscar() async {
    final row = await _client.from('configuracoes').select().maybeSingle();
    return row == null ? null : Configuracao.fromJson(row);
  }

  @override
  Future<void> atualizar(Configuracao configuracao) async => _client
      .from('configuracoes')
      .upsert(configuracao.toJson(userId: _userId), onConflict: 'user_id');
  @override
  Future<void> excluir() async =>
      _client.from('configuracoes').delete().eq('user_id', _userId);
}
