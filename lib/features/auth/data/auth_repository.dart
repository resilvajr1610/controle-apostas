import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get changes => _client.auth.onAuthStateChange;

  Future<void> entrar(String email, String senha) => _client.auth
      .signInWithPassword(email: email.trim(), password: senha)
      .then((_) {});

  Future<void> sair() => _client.auth.signOut();
}
