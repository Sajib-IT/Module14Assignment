import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  static const String baseUrl = 'http://35.73.30.144:2008/api/v1';

  Future<List<ProductModel>> fetchProducts() async {
    final url = Uri.parse('$baseUrl/ReadProduct');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final Map<String, dynamic> decoded = json.decode(resp.body);
      final data = decoded['data'] as List<dynamic>? ?? [];
      return data
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load products (${resp.statusCode})');
    }
  }

  // Get product by id
  Future<ProductModel> fetchProductById(String id) async {
    final url = Uri.parse('$baseUrl/ReadProductById/$id');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final Map<String, dynamic> decoded = json.decode(resp.body);
      final data = decoded['data'];
      if (data is Map<String, dynamic>) {
        return ProductModel.fromJson(data);
      } else if (data is List && data.isNotEmpty) {
        return ProductModel.fromJson(data[0] as Map<String, dynamic>);
      } else {
        throw Exception('Product data malformed');
      }
    } else {
      throw Exception('Failed to load product (${resp.statusCode})');
    }
  }

  // Create product
  Future<bool> createProduct(ProductModel product) async {
    final url = Uri.parse('$baseUrl/CreateProduct');
    final resp = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(product.toJson()),
    );
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      // backend might return custom structure. We assume success /status.
      return true;
    } else {
      throw Exception('Failed to create product (${resp.statusCode})');
    }
  }

  // Update product (POST /UpdateProduct/{id})
  Future<bool> updateProduct(String id, ProductModel product) async {
    final url = Uri.parse('$baseUrl/UpdateProduct/$id');
    final resp = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(product.toJson()),
    );
    if (resp.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to update product (${resp.statusCode})');
    }
  }

  // Delete product (GET /DeleteProduct/{id})
  Future<bool> deleteProduct(String id) async {
    final url = Uri.parse('$baseUrl/DeleteProduct/$id');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to delete product (${resp.statusCode})');
    }
  }
}
