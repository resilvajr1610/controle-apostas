abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static void validate() {
    if (supabaseUrl.trim().isEmpty || supabasePublishableKey.trim().isEmpty) {
      throw StateError(
        'Configuração ausente. Informe SUPABASE_URL e '
        'SUPABASE_PUBLISHABLE_KEY com --dart-define.',
      );
    }
    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      throw StateError('SUPABASE_URL deve ser uma URL HTTPS válida.');
    }
  }
}
