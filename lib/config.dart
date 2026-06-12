// lib/config.dart
class AppConfig {
  // 🔧 Тот же MockAPI URL что и в клиентском приложении
  static const String mockApiBase =
      'https://69a007f73188b0b1d537859e.mockapi.io';

  static const String productsEndpoint = '$mockApiBase/products';
  static const String ordersEndpoint   = '$mockApiBase/orders';

  // Данные для входа администратора
  static const String adminEmail    = 'admin@beautyhall.com';
  static const String adminPassword = 'admin123';
}
