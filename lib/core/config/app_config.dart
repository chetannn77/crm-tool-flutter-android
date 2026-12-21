class AppConfig {
  AppConfig._();

  static const String appName = 'CRM TOOL';
  static const String appVersion = '1.1.0';
  static const int buildNumber = 2;
  static const String androidPackageId = 'com.crmtool.app';
  static const String windowsAppUserModelId = 'com.crmtool.app.desktop';
  static const String windowsNotificationGuid =
      'a7c4e291-5f3b-4d8e-9b2a-3c6f1d8e7a40';

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );
  static const String updateManifestUrl = String.fromEnvironment(
    'UPDATE_MANIFEST_URL',
    defaultValue:
        'https://raw.githubusercontent.com/chetannn77/crm-tool-flutter-android/main/version.json',
  );
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://harva-crm.vercel.app/privacy',
  );

  static bool get hasSupabase =>
      _isValidSupabaseUrl(supabaseUrl.trim()) &&
      _isValidPublishableKey(supabaseAnonKey.trim());

  static bool _isValidSupabaseUrl(String value) {
    if (value.isEmpty) return false;
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAuthority) return false;
    final isLocal =
        uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '10.0.2.2';
    return uri.scheme == 'https' || (isLocal && uri.scheme == 'http');
  }

  static bool _isValidPublishableKey(String value) {
    if (value.isEmpty) return false;
    if (value.startsWith('sb_publishable_')) return true;
    // Legacy JWT anon key check (reject service_role keys in client builds).
    final parts = value.split('.');
    return parts.length == 3 && !value.startsWith('sb_secret_');
  }
}
