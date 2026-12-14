/// Konfigurasi alamat backend Laravel Campus Service.
class ApiConfig {
  ApiConfig._();

  /// Base URL REST API.
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  /// Host backend (untuk membentuk URL berkas statis bila diperlukan).
  static const String host = 'http://127.0.0.1:8000';
}
