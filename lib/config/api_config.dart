class ApiConfig {
  // Default for a physical Android device using adb reverse tcp:8080 tcp:8080.
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://192.168.7.104:8080/api',
  );
}
