enum AppEnvironment { staging, production }

class AppConfig {
  const AppConfig({required this.environment, required this.baseUrl});

  final AppEnvironment environment;
  final String baseUrl;

  bool get isProduction => environment == AppEnvironment.production;

  static const AppConfig staging = AppConfig(
    environment: AppEnvironment.staging,
    baseUrl: 'https://api.example.com/api/v1',
  );
}