import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  group('Backend Integration Tests', () {
    test('Backend health check', () async {
      final response = await http.get(
        Uri.parse('http://localhost:3000/api/health'),
      );
      
      expect(response.statusCode, 200);
      
      final data = json.decode(response.body);
      expect(data['status'], 'OK');
    });

    test('Inventory endpoint', () async {
      final response = await http.get(
        Uri.parse('http://localhost:3000/api/inventory'),
      );
      
      expect(response.statusCode, 200);
      
      final data = json.decode(response.body);
      expect(data, isA<Map<String, dynamic>>());
      expect(data['totalProducts'], isA<int>());
      expect(data['totalValue'], isA<num>());
      expect(data['products'], isA<List>());
    });

    test('Analytics endpoint', () async {
      final response = await http.get(
        Uri.parse('http://localhost:3000/api/analytics/daily-utility'),
      );
      
      expect(response.statusCode, 200);
      
      final data = json.decode(response.body);
      expect(data, isA<Map<String, dynamic>>());
      expect(data['totalRevenue'], isA<num>());
      expect(data['totalCost'], isA<num>());
      expect(data['profit'], isA<num>());
    });
  });
}
