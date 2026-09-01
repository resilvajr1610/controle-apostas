import 'package:apostas/features/regras/domain/models/regra.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class RegrasRepository {
  Future<List<Regra>> listar();
  Future<void> criar(Regra regra);
  Future<void> atualizar(Regra regra);
  Future<void> excluir(String id);
  Future<void> reordenar(List<Regra> regras);
}

class SupabaseRegrasRepository implements RegrasRepository {
  SupabaseRegrasRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _userId =>
      _client.auth.currentUser?.id ??
      (throw StateError('Usuário não autenticado.'));

  @override
  Future<List<Regra>> listar() async {
    final rows = await _client
        .from('regras')
        .select()
        .eq('ativo', true)
        .order('ordem', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(Regra.fromJson).toList();
  }

  @override
  Future<void> criar(Regra regra) async =>
      _client.from('regras').insert(regra.toJsonForInsert(criadoPor: _userId));

  @override
  Future<void> atualizar(Regra regra) async =>
      _client.from('regras').update(regra.toJsonForUpdate()).eq('id', regra.id);

  @override
  Future<void> excluir(String id) async =>
      _client.from('regras').delete().eq('id', id);

  @override
  Future<void> reordenar(List<Regra> regras) async {
    for (final regra in regras) {
      await _client
          .from('regras')
          .update({'ordem': regra.ordem})
          .eq('id', regra.id)
          .select('id')
          .single();
    }
  }
}
