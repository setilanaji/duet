/// Supabase configuration. Mirrors the EXPO_PUBLIC_* and NEXT_PUBLIC_*
/// variables in the root .env.example and config/production-env.example.
///
/// Override at build time:
///   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJ... \
///               --dart-define=AUTH_REDIRECT_URL=duet://auth/callback
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String authRedirectUrl = String.fromEnvironment(
    'AUTH_REDIRECT_URL',
    defaultValue: 'duet://auth/callback',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
