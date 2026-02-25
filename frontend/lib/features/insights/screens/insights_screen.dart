import 'package:flutter/material.dart';
import 'package:ledgerly_v3/core/services/api_service.dart';
import 'package:ledgerly_v3/core/theme/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? insights;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadInsights();
  }

  Future<void> loadInsights() async {
    try {
      final data = await ApiService.get('v3/insights');
      setState(() {
        insights = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String formatCurrency(dynamic value) {
    final number = (value ?? 0).toDouble();
    return "₦${number.toStringAsFixed(0)}";
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        body: Center(child: Text(errorMessage!)),
      );
    }

    final netProfit = insights?['netProfit'] ?? 0;
    final totalRevenue = insights?['totalRevenue'] ?? 0;
    final totalExpenses = insights?['totalExpenses'] ?? 0;
    final grossProfit = insights?['grossProfit'] ?? 0;
    final profitMargin = insights?['profitMargin'] ?? 0;
    final topProducts = insights?['topProducts'] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF9),
      body: RefreshIndicator(
        onRefresh: loadInsights,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 40),

              /// Greeting
              const Text(
                "Good morning 👋",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              /// NET PROFIT CARD
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF003B2E), Color(0xFF0C8F7D)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Net Profit",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formatCurrency(netProfit),
                      style: const TextStyle(
                        fontSize: 36,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Margin: ${profitMargin.toStringAsFixed(1)}%",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// GRID CARDS
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.2,
                children: [

                  /// TOTAL SALES
                  _buildClickableCard(
                    title: "Total Sales",
                    value: formatCurrency(totalRevenue),
                    color: Colors.blue.shade100,
                    textColor: Colors.blue,
                    onTap: () {
                      Navigator.pushNamed(context, '/sales_catalogue');
                    },
                  ),

                  /// PRODUCT GROSS PROFIT
                  _buildClickableCard(
                    title: "Product Profit",
                    value: formatCurrency(grossProfit),
                    color: Colors.green.shade100,
                    textColor: Colors.green,
                    onTap: () {
                      Navigator.pushNamed(context, '/products_catalogue');
                    },
                  ),

                  /// TOTAL EXPENSES
                  _buildClickableCard(
                    title: "Total Expenses",
                    value: formatCurrency(totalExpenses),
                    color: Colors.red.shade100,
                    textColor: Colors.red,
                    onTap: () {
                      Navigator.pushNamed(context, '/expenses_catalogue');
                    },
                  ),

                  /// BUSINESS MARGIN
                  _buildCard(
                    title: "Business Margin",
                    value: "${profitMargin.toStringAsFixed(1)}%",
                    color: Colors.orange.shade100,
                    textColor: Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              /// TOP PRODUCTS
              const Text(
                "Top Performing Products",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topProducts.length,
                itemBuilder: (context, index) {
                  final product = topProducts[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['name'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(
                            "Revenue: ${formatCurrency(product['revenue'])}"),
                        Text(
                            "Gross Profit: ${formatCurrency(product['grossProfit'])}"),
                        Text(
                            "Margin: ${product['margin'].toStringAsFixed(1)}%"),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClickableCard({
    required String title,
    required String value,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: _buildCard(
        title: title,
        value: value,
        color: color,
        textColor: textColor,
      ),
    );
  }
}