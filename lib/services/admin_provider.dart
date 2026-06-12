// lib/services/admin_provider.dart
import 'package:flutter/foundation.dart';
import '../config.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import 'api_service.dart';

class AdminProvider extends ChangeNotifier {
  final _api = ApiService();

  List<ProductModel> _products = [];
  List<OrderModel> _orders = [];
  bool _productsLoading = false;
  bool _ordersLoading = false;
  String? _error;
  bool _loggedIn = false;

  List<ProductModel> get products => _products;
  List<OrderModel> get orders => _orders;
  bool get isLoading => _productsLoading || _ordersLoading;
  bool get isProductsLoading => _productsLoading;
  bool get isOrdersLoading => _ordersLoading;
  String? get error => _error;
  bool get isLoggedIn => _loggedIn;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ─── Авторизация ──────────────────────────────────────────

  bool login(String email, String password) {
    if (email == AppConfig.adminEmail && password == AppConfig.adminPassword) {
      _loggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _loggedIn = false;
    _products = [];
    _orders = [];
    notifyListeners();
  }

  // ─── Товары ───────────────────────────────────────────────

  Future<void> loadProducts() async {
    _productsLoading = true;
    notifyListeners();
    try {
      _products = await _api.getProducts();
    } catch (e) {
      _error = 'Ошибка загрузки товаров: $e';
    } finally {
      _productsLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(ProductModel p) async {
    _productsLoading = true;
    notifyListeners();
    try {
      final created = await _api.createProduct(p);
      if (created != null) {
        _products.insert(0, created);
        return true;
      } else {
        _error = 'Сервер не вернул данные о товаре';
      }
    } catch (e) {
      _error = 'Ошибка добавления товара: $e';
    } finally {
      _productsLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> editProduct(String id, Map<String, dynamic> data) async {
    _productsLoading = true;
    notifyListeners();
    try {
      final updated = await _api.updateProduct(id, data);
      if (updated != null) {
        final idx = _products.indexWhere((p) => p.id == id);
        if (idx >= 0) _products[idx] = updated;
        return true;
      } else {
        _error = 'Сервер не вернул данные о товаре';
      }
    } catch (e) {
      _error = 'Ошибка обновления товара: $e';
    } finally {
      _productsLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteProduct(String id) async {
    final ok = await _api.deleteProduct(id);
    if (ok) {
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
    }
    return ok;
  }

  // ─── Заказы ───────────────────────────────────────────────

  Future<void> loadOrders() async {
    _ordersLoading = true;
    notifyListeners();
    try {
      _orders = await _api.getOrders();
      _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = 'Ошибка загрузки заказов: $e';
    } finally {
      _ordersLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(String id, String status) async {
    _ordersLoading = true;
    notifyListeners();
    try {
      final updated = await _api.updateOrderStatus(id, status);
      if (updated != null) {
        final idx = _orders.indexWhere((o) => o.id == id);
        if (idx >= 0) _orders[idx] = updated;
        return true;
      } else {
        _error = 'Ошибка обновления статуса заказа';
      }
    } catch (e) {
      _error = 'Ошибка обновления статуса: $e';
    } finally {
      _ordersLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> deleteOrder(String id) async {
    final ok = await _api.deleteOrder(id);
    if (ok) {
      _orders.removeWhere((o) => o.id == id);
      notifyListeners();
    }
    return ok;
  }
}
