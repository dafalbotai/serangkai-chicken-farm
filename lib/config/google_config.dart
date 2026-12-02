/// Konfigurasi OAuth Client ID dari Google Cloud Console.
/// Isi langsung string di defaultValue, atau kirim via:
/// --dart-define=GOOGLE_WEB_CLIENT_ID=xxxx.apps.googleusercontent.com
class GoogleConfig {
  static const String webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  static bool get isConfigured => webClientId.trim().isNotEmpty;
}
