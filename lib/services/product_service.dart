import 'package:dio/dio.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _apiService = ApiService();

  // Get products for a chat
  Future<List<dynamic>> getProducts(int chatId, {String? category, bool? available}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null) queryParams['category'] = category;
      if (available != null) queryParams['available'] = available.toString();

      final response = await _apiService.dio.get(
        '/ecommerce/$chatId/products',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Create product (admin only)
  Future<Map<String, dynamic>> createProduct(
    int chatId, {
    required String name,
    required double price,
    String? description,
    String? imageUrl,
    int? stock,
    String? category,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/ecommerce/$chatId/products',
        data: {
          'name': name,
          'price': price,
          'description': description,
          'imageUrl': imageUrl,
          'stock': stock,
          'category': category,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Update product (admin only)
  Future<Map<String, dynamic>> updateProduct(
    int productId, {
    String? name,
    double? price,
    String? description,
    String? imageUrl,
    int? stock,
    String? category,
    bool? isAvailable,
  }) async {
    try {
      final response = await _apiService.dio.put(
        '/ecommerce/products/$productId',
        data: {
          'name': name,
          'price': price,
          'description': description,
          'imageUrl': imageUrl,
          'stock': stock,
          'category': category,
          'isAvailable': isAvailable,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Delete product (admin only)
  Future<void> deleteProduct(int productId) async {
    try {
      await _apiService.dio.delete('/ecommerce/products/$productId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Place order
  Future<Map<String, dynamic>> placeOrder(
    int chatId, {
    required int productId,
    required int quantity,
    String? deliveryAddress,
    String? phone,
    String? notes,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/ecommerce/$chatId/orders',
        data: {
          'productId': productId,
          'quantity': quantity,
          'deliveryAddress': deliveryAddress,
          'phone': phone,
          'notes': notes,
        },
      );
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Get orders
  Future<List<dynamic>> getOrders(int chatId, {String? status, bool? myOrders}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (myOrders != null) queryParams['myOrders'] = myOrders.toString();

      final response = await _apiService.dio.get(
        '/ecommerce/$chatId/orders',
        queryParameters: queryParams,
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Confirm order (admin only)
  Future<Map<String, dynamic>> confirmOrder(int orderId) async {
    try {
      final response = await _apiService.dio.put('/ecommerce/orders/$orderId/confirm');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Cancel order
  Future<Map<String, dynamic>> cancelOrder(int orderId) async {
    try {
      final response = await _apiService.dio.put('/ecommerce/orders/$orderId/cancel');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response != null) {
        final data = error.response!.data;
        if (data is Map && data.containsKey('error')) {
          return data['error'];
        }
      }
      return error.message ?? 'Network error';
    }
    return error.toString();
  }
}
