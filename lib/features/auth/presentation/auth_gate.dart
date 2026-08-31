import 'dart:async';
import 'package:apostas/features/auth/data/auth_repository.dart';
import 'package:apostas/features/auth/presentation/pages/login_page.dart';
import 'package:apostas/shared/widgets/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthRepository _auth;
  StreamSubscription<AuthState>? _subscription;
  User? _user;

  @override
  void initState() {
    super.initState();
    _auth = AuthRepository();
    _user = _auth.currentUser;
    _subscription = _auth.changes.listen((state) {
      if (mounted) setState(() => _user = state.session?.user);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _user == null ? const LoginPage() : AppShell(key: ValueKey(_user!.id));
}
