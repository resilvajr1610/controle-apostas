import 'package:apostas/features/estrategias/domain/models/estrategia.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EstrategiasRepository {
  EstrategiasRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;
  final SupabaseClient _client;
  Future<List<Estrategia>> listarAtivas() async {
    final rows = await _client
        .from('estrategias')
        .select('codigo,nome')
        .eq('ativo', true)
        .order('ordem');
    return rows.map(Estrategia.fromJson).toList();
  }
}
