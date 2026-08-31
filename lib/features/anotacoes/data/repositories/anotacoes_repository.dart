import 'package:apostas/features/anotacoes/domain/models/anotacao.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AnotacoesRepository {
  Future<void> criar(Anotacao anotacao);
  Future<List<Anotacao>> listar();
  Future<Anotacao?> buscarPorId(String id);
  Future<void> atualizar(Anotacao anotacao);
  Future<void> excluir(String id);
}

class SupabaseAnotacoesRepository implements AnotacoesRepository {
  SupabaseAnotacoesRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;
  String get _userId =>
      _client.auth.currentUser?.id ??
      (throw StateError('Usuário não autenticado.'));
  @override
  Future<void> criar(Anotacao anotacao) async => _client
      .from('anotacoes')
      .insert(anotacao.toJsonForInsert(userId: _userId));
  @override
  Future<List<Anotacao>> listar() async {
    final rows = await _client
        .from('anotacoes')
        .select()
        .order('criado_em', ascending: false);
    return rows.map(Anotacao.fromJson).toList();
  }

  @override
  Future<Anotacao?> buscarPorId(String id) async {
    final row = await _client
        .from('anotacoes')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : Anotacao.fromJson(row);
  }

  @override
  Future<void> atualizar(Anotacao anotacao) async => _client
      .from('anotacoes')
      .update(anotacao.toJsonForUpdate())
      .eq('id', anotacao.id);
  @override
  Future<void> excluir(String id) async =>
      _client.from('anotacoes').delete().eq('id', id);
}
