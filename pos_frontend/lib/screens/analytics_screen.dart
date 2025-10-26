import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/analytics_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsService>().fetchAllAnalytics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<AnalyticsService>(
        builder: (context, analyticsService, child) {
          if (analyticsService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Daily Utility Card
                if (analyticsService.dailyUtility != null)
                  _buildDailyUtilityCard(analyticsService.dailyUtility!),

                const SizedBox(height: 16),

                // Indicators Card
                if (analyticsService.indicators != null)
                  _buildIndicatorsCard(analyticsService.indicators!),

                const SizedBox(height: 16),

                // Inventory Value Card
                if (analyticsService.inventoryValue != null)
                  _buildInventoryValueCard(analyticsService.inventoryValue!),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyUtilityCard(Map<String, dynamic> data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daily Utility',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Total Revenue',
                    '\$${data['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                    Colors.green,
                    Icons.trending_up,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Total Cost',
                    '\$${data['totalCost']?.toStringAsFixed(2) ?? '0.00'}',
                    Colors.red,
                    Icons.trending_down,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Profit',
                    '\$${data['profit']?.toStringAsFixed(2) ?? '0.00'}',
                    Colors.blue,
                    Icons.account_balance_wallet,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Profit Margin',
                    '${data['profitMargin']?.toStringAsFixed(1) ?? '0.0'}%',
                    Colors.orange,
                    Icons.percent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorsCard(Map<String, dynamic> data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Indicators (${data['period'] ?? '7 days'})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildIndicatorSection(
                    'Sales',
                    data['sales'],
                    Colors.green,
                    Icons.shopping_cart,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildIndicatorSection(
                    'Purchases',
                    data['purchases'],
                    Colors.blue,
                    Icons.shopping_bag,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildIndicatorSection(
              'Cash Flow',
              data['cashFlow'],
              data['cashFlow']?['total'] > 0 ? Colors.green : Colors.red,
              Icons.account_balance,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryValueCard(Map<String, dynamic> data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Inventory Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Total Value',
                    '\$${data['totalValue']?.toStringAsFixed(2) ?? '0.00'}',
                    Colors.purple,
                    Icons.inventory,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Total Products',
                    '${data['totalProducts'] ?? 0}',
                    Colors.indigo,
                    Icons.inventory_2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Low Stock Items',
                    '${data['lowStockCount'] ?? 0}',
                    Colors.orange,
                    Icons.warning,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Average Value',
                    '\$${data['averageValue']?.toStringAsFixed(2) ?? '0.00'}',
                    Colors.teal,
                    Icons.analytics,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIndicatorSection(String title, Map<String, dynamic>? data, Color color, IconData icon) {
    if (data == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${data['total']?.toStringAsFixed(2) ?? '0.00'}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${data['count'] ?? 0} transactions',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Avg: \$${data['dailyAverage']?.toStringAsFixed(2) ?? '0.00'}/day',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
