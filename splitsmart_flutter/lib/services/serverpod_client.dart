import 'package:splitsmart_client/splitsmart_client.dart';
import '../core/app_config.dart';

Client _client = Client(
  AppConfig.serverUrl,
  connectionTimeout: const Duration(seconds: 30),
);

/// Shared Serverpod client instance configured from [AppConfig.serverUrl].
Client get serverpodClient => _client;

/// Rebuilds the shared client when the user switches Server URL at runtime
/// (e.g. between Emulator `10.0.2.2`, Laptop Wi-Fi IP, or USB `localhost`).
void updateServerpodUrl(String url) {
  final normalized = url.endsWith('/') ? url : '$url/';
  AppConfig.serverUrl = normalized;
  _client = Client(
    normalized,
    connectionTimeout: const Duration(seconds: 30),
  );
}
