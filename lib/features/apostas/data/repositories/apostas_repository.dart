import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class ApostasRepository {
  Future<void> criar(Aposta aposta);
  Future<List<Aposta>> listar();
  Future<Aposta?> buscarPorId(String id);
  Future<void> atualizar(Aposta aposta);
  Future<void> excluir(String id);
}

class SupabaseApostasRepository implements ApostasRepository {
  SupabaseApostasRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;
  String get _userId =>
      _client.auth.currentUser?.id ??
      (throw StateError('Usuário não autenticado.'));
  @override
  Future<void> criar(Aposta aposta) async =>
      _client.from('apostas').insert(aposta.toJsonForInsert(userId: _userId));
  @override
  Future<List<Aposta>> listar() async {
    final rows = await _client
        .from('apostas')
        .select()
        .order('data', ascending: false)
        .order('criado_em', ascending: false);
    return rows.map(Aposta.fromJson).toList();
  }

  @override
  Future<Aposta?> buscarPorId(String id) async {
    final row = await _client
        .from('apostas')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : Aposta.fromJson(row);
  }

  @override
  Future<void> atualizar(Aposta aposta) async => _client
      .from('apostas')
      .update(aposta.toJsonForUpdate())
      .eq('id', aposta.id);
  @override
  Future<void> excluir(String id) async =>
      _client.from('apostas').delete().eq('id', id);
}
