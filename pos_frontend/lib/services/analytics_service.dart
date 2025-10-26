import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class AnalyticsService extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:3000/api';
  
  Map<String, dynamic>? _dailyUtility;
  Map<String, dynamic>? _indicators;
  Map<String, dynamic>? _inventoryValue;
  bool _isLoading = false;

  Map<String, dynamic>? get dailyUtility => _dailyUtility;
  Map<String, dynamic>? get indicators => _indicators;
  Map<String, dynamic>? get inventoryValue => _inventoryValue;
  bool get isLoading => _isLoading;

  Future<void> fetchDailyUtility({String? date}) async {
    _isLoading = true;
    notifyListeners();

    try {
      String url = '$baseUrl/analytics/daily-utility';
      if (date != null) {
        url += '?date=$date';
      }
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        _dailyUtility = json.decode(response.body);
      }
    } catch (e) {
      print('Error fetching daily utility: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchIndicators({String period = '7'}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/analytics/indicators?period=$period')
      );
      
      if (response.statusCode == 200) {
        _indicators = json.decode(response.body);
      }
    } catch (e) {
      print('Error fetching indicators: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchInventoryValue() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$baseUrl/analytics/inventory-value'));
      
      if (response.statusCode == 200) {
        _inventoryValue = json.decode(response.body);
      }
    } catch (e) {
      print('Error fetching inventory value: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchAllAnalytics() async {
    await Future.wait([
      fetchDailyUtility(),
      fetchIndicators(),
      fetchInventoryValue(),
    ]);
  }
}
