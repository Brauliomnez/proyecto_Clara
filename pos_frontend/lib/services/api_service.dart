import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../models/product.dart';

class ApiService extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:3000/api';
  
  List<Product> _products = [];
  double _totalValue = 0;
  List<Product> _lowStockProducts = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  double get totalValue => _totalValue;
  List<Product> get lowStockProducts => _lowStockProducts;
  bool get isLoading => _isLoading;

  Future<void> fetchInventory() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$baseUrl/inventory'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        _totalValue = (data['totalValue'] ?? 0).toDouble();
        _lowStockProducts = (data['lowStockProducts'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error fetching inventory: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(Product product) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/inventory'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(product.toJson()),
      );

      if (response.statusCode == 201) {
        await fetchInventory();
      }
    } catch (e) {
      print('Error adding product: $e');
    }
  }

  Future<void> updateProduct(String id, Product product) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/inventory/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(product.toJson()),
      );

      if (response.statusCode == 200) {
        await fetchInventory();
      }
    } catch (e) {
      print('Error updating product: $e');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/inventory/$id'));

      if (response.statusCode == 200) {
        await fetchInventory();
      }
    } catch (e) {
      print('Error deleting product: $e');
    }
  }

  Future<void> updateStock(String id, int quantity, String operation) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/inventory/$id/stock'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'quantity': quantity,
          'operation': operation,
        }),
      );

      if (response.statusCode == 200) {
        await fetchInventory();
      }
    } catch (e) {
      print('Error updating stock: $e');
    }
  }
}
