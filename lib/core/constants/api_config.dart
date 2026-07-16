/// Konfigurasi API terpusat.
/// Ganti [baseUrl] jika ingin switch antara development dan production.
class ApiConfig {
  // ── Production (VPS) ──
  // static const String baseUrl = 'https://nusahealth.infinitelearningstudent.id';

  // ── Development (uncomment salah satu jika perlu) ──
  // static const String baseUrl = 'http://localhost:5000';       // Web / Windows
  static const String baseUrl = 'http://192.168.1.7:5000'; // Android Emulator

  /// Base API URL: /api
  static const String apiUrl = '${ApiConfig.baseUrl}/api';

  /// Auth API URL: /api/auth
  static const String authUrl = '${ApiConfig.apiUrl}/auth';
}
