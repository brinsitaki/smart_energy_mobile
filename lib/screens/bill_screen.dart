import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:smart_energy/widgets/custom_appbar.dart';
import 'package:smart_energy/widgets/custom_drawer.dart';
import 'package:smart_energy/widgets/custom_end_drawer.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> {
  /// 🔗 YOUR RENDER API
  final String baseUrl = "https://smart-energy-backend-v954.onrender.com";

  double selectedPrice = 0.15;
  double taxRate = 0;

  bool isLoading = true;

  /// LIVE DATA
  double todayConsumption = 0;

  /// PREDICTION DATA
  double monthlyEnergy = 0;
  double monthlyBill = 0;
  double avgDailyCost = 0;
  double stegPrice = 0;

  @override
  void initState() {
    super.initState();

    loadData();
  }

  /// ==================================================
  /// LOAD API DATA
  /// ==================================================

  Future<void> loadData() async {
    try {
      /// ==========================
      /// LIVE API
      /// ==========================

      final liveResponse = await http.get(Uri.parse("$baseUrl/live"));

      if (liveResponse.statusCode == 200) {
        final liveData = jsonDecode(liveResponse.body);

        /// power_kw * 24h
        todayConsumption = (liveData["power_kw"] ?? 0) * 24;
      }

      /// ==========================
      /// PREDICT API
      /// ==========================

      final predictResponse = await http.get(Uri.parse("$baseUrl/predict"));

      if (predictResponse.statusCode == 200) {
        final predictData = jsonDecode(predictResponse.body);

        final summary = predictData["monthly_summary"];

        monthlyEnergy = (summary["predicted_total_energy_kwh"] ?? 0).toDouble();

        monthlyBill = (summary["estimated_total_bill_tnd"] ?? 0).toDouble();

        avgDailyCost = (summary["average_daily_cost_tnd"] ?? 0).toDouble();

        stegPrice = (summary["steg_price_per_kwh_tnd"] ?? 0).toDouble();

        selectedPrice = stegPrice;
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double baseCost = todayConsumption * selectedPrice;

    double tax = baseCost * (taxRate / 100);

    double total = baseCost + tax;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),

      /// 🔝 APP BAR
      appBar: CustomAppBar(
        title: "Bill Calculator",
        leading: Icons.menu,
        notificationCount: 3,
      ),

      drawer: customDrawer(context),

      endDrawer: customEndDrawer(),

      body:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Colors.orange),
              )
              : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  /// 💰 PRICE CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15161B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Electricity Price per kWh",
                          style: TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${selectedPrice.toStringAsFixed(3)} TND",
                              style: const TextStyle(
                                fontSize: 22,
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E1F25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text("STEG"),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            priceChip(0.075),
                            priceChip(0.108),
                            priceChip(0.162),
                            priceChip(0.285),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 📊 CONSUMPTION CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15161B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            const Text(
                              "Today",
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 6),

                            Text("${todayConsumption.toStringAsFixed(2)} kWh"),
                          ],
                        ),

                        Column(
                          children: [
                            const Text(
                              "This Month",
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 6),

                            Text("${monthlyEnergy.toStringAsFixed(2)} kWh"),
                          ],
                        ),

                        Column(
                          children: [
                            const Text(
                              "Estimated Bill",
                              style: TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 6),

                            Text("${monthlyBill.toStringAsFixed(2)} TND"),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 🧾 COST CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15161B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Today's Cost",
                          style: TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "${total.toStringAsFixed(2)} TND",
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        costRow("Base Cost", baseCost),

                        costRow("Tax (${taxRate.toInt()}%)", tax),

                        const Divider(),

                        costRow("Total", total, highlight: true),

                        const SizedBox(height: 16),

                        /// 🎚 TAX SLIDER
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Tax Rate"),

                            Slider(
                              value: taxRate,
                              min: 0,
                              max: 30,
                              activeColor: Colors.orange,
                              onChanged: (value) {
                                setState(() {
                                  taxRate = value;
                                });
                              },
                            ),

                            Text("${taxRate.toInt()}%"),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 📊 PROJECTED BILL
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15161B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Projected Monthly Bill",
                          style: TextStyle(color: Colors.grey),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "${monthlyBill.toStringAsFixed(2)} TND",
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Stack(
                          children: [
                            Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade800,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            FractionallySizedBox(
                              widthFactor: (monthlyBill / 300).clamp(0.0, 1.0),
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text("Low", style: TextStyle(color: Colors.grey)),

                            Text(
                              "Average",
                              style: TextStyle(color: Colors.grey),
                            ),

                            Text("High", style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
    );
  }

  /// 🔘 PRICE CHIP
  Widget priceChip(double price) {
    bool isSelected = selectedPrice == price;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPrice = price;
        });
      },

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.transparent,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(color: Colors.grey.shade800),
        ),

        child: Text(price.toStringAsFixed(3)),
      ),
    );
  }

  /// 💵 COST ROW
  Widget costRow(String title, double value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),

          Text(
            "${value.toStringAsFixed(2)} TND",

            style: TextStyle(
              color: highlight ? Colors.orange : Colors.white,

              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
