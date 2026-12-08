/// Build-time configuration.
///
/// Values are injected with `--dart-define`, so no URL or secret is
/// hardcoded in the source tree:
///
/// ```bash
/// flutter run -d chrome --dart-define=API_URL=http://localhost:3000/api/v1
/// flutter build web --release --dart-define=API_URL=https://<backend>/api/v1
/// ```
///
/// On the Android emulator the host machine is reachable at `10.0.2.2`,
/// not `localhost`.
abstract final class AppConfig {
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  /// The backend free tier may sleep; the first request can take ~50s.
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);

  static const int defaultPageSize = 10;
}
