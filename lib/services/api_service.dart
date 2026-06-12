// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';

class ApiService {
  static final ApiService _i = ApiService._();
  factory ApiService() => _i;
  ApiService._();

  final _headers = {'Content-Type': 'application/json'};

  // ─── PRODUCTS ─────────────────────────────────────────────

  Future<List<ProductModel>> getProducts() async {
    try {
      final res = await http
          .get(Uri.parse(AppConfig.productsEndpoint), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => ProductModel.fromJson(e)).toList();
      }
    } catch (e) { print('[API] getProducts: $e'); }
    return [];
  }

  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final res = await http
          .get(Uri.parse('${AppConfig.productsEndpoint}?category=$category'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => ProductModel.fromJson(e)).toList();
      }
    } catch (e) { print('[API] getProductsByCategory: $e'); }
    return [];
  }

  Future<ProductModel?> createProduct(ProductModel p) async {
    try {
      final res = await http
          .post(Uri.parse(AppConfig.productsEndpoint), headers: _headers, body: jsonEncode(p.toJson()))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 || res.statusCode == 201) {
        return ProductModel.fromJson(jsonDecode(res.body));
      }
      print('[API] createProduct failed: ${res.statusCode} ${res.body}');
    } catch (e) { print('[API] createProduct: $e'); }
    return null;
  }

  Future<ProductModel?> updateProduct(String id, Map<String, dynamic> data) async {
    try {
      final res = await http
          .put(Uri.parse('${AppConfig.productsEndpoint}/$id'), headers: _headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 || res.statusCode == 201) {
        return ProductModel.fromJson(jsonDecode(res.body));
      }
      print('[API] updateProduct failed: ${res.statusCode} ${res.body}');
    } catch (e) { print('[API] updateProduct: $e'); }
    return null;
  }

  Future<bool> deleteProduct(String id) async {
    try {
      final res = await http
          .delete(Uri.parse('${AppConfig.productsEndpoint}/$id'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      return res.statusCode == 200;
    } catch (e) { print('[API] deleteProduct: $e'); return false; }
  }

  // ─── ORDERS ───────────────────────────────────────────────

  Future<List<OrderModel>> getOrders() async {
    try {
      final res = await http
          .get(Uri.parse(AppConfig.ordersEndpoint), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => OrderModel.fromJson(e)).toList();
      }
    } catch (e) { print('[API] getOrders: $e'); }
    return [];
  }

  Future<OrderModel?> createOrder(OrderModel o) async {
    try {
      final res = await http
          .post(Uri.parse(AppConfig.ordersEndpoint), headers: _headers, body: jsonEncode(o.toJson()))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 || res.statusCode == 201) {
        return OrderModel.fromJson(jsonDecode(res.body));
      }
      print('[API] createOrder failed: ${res.statusCode} ${res.body}');
    } catch (e) { print('[API] createOrder: $e'); }
    return null;
  }

  Future<OrderModel?> updateOrderStatus(String id, String status) async {
    try {
      final res = await http
          .put(Uri.parse('${AppConfig.ordersEndpoint}/$id'), headers: _headers, body: jsonEncode({'status': status}))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 || res.statusCode == 201) {
        return OrderModel.fromJson(jsonDecode(res.body));
      }
      print('[API] updateOrderStatus failed: ${res.statusCode} ${res.body}');
    } catch (e) { print('[API] updateOrderStatus: $e'); }
    return null;
  }

  Future<bool> deleteOrder(String id) async {
    try {
      final res = await http
          .delete(Uri.parse('${AppConfig.ordersEndpoint}/$id'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      return res.statusCode == 200;
    } catch (e) { print('[API] deleteOrder: $e'); return false; }
  }
}
