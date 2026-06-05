import 'package:http/http.dart' as http;

/// Singleton del cliente HTTP.
/// Se instancia una sola vez en main.dart y se inyecta a cada DataSource.
class AppHttpClient {
  AppHttpClient._();
  static final http.Client instance = http.Client();
}
