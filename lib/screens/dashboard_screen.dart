import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:smart_energy/widgets/animated_line_chart.dart';
import 'package:smart_energy/widgets/custom_appbar.dart';
import 'package:smart_energy/widgets/custom_drawer.dart';
import 'package:smart_energy/widgets/custom_end_drawer.dart';
import 'package:smart_energy/widgets/electric_equalizer_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  /// =========================
  /// ESP32 TIME PARSER
  /// =========================
  DateTime parseEsp32Time(String id) {
    return DateTime(
      int.parse(id.substring(0, 4)),
      int.parse(id.substring(4, 6)),
      int.parse(id.substring(6, 8)),
      int.parse(id.substring(8, 10)),
      int.parse(id.substring(10, 12)),
      int.parse(id.substring(12, 14)),
    );
  }

  /// =========================
  /// ONLINE / OFFLINE LOGIC
  /// =========================
  String getEspStatus(DateTime lastTime) {
    final diff = DateTime.now().difference(lastTime);

    if (diff.inMinutes >= 2) {
      return "Offline";
    }
    return "Online";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),

      appBar: CustomAppBar(
        title: "Dashboard",
        leading: Icons.menu,
        notificationCount: 3,
      ),

      drawer: customDrawer(context),
      endDrawer: customEndDrawer(),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("LIVE MONITOR", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),

          const SizedBox(height: 220, child: ElectricEqualizerChart()),

          const SizedBox(height: 20),

          /// =========================
          /// INFO CARDS + ESP32 STATUS
          /// =========================
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('energy').snapshots(),

            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Text(
                  "No data found",
                  style: TextStyle(color: Colors.white),
                );
              }

              final docs = snapshot.data!.docs;

              docs.sort((a, b) => b.id.compareTo(a.id));

              final latestDoc = docs.first;
              final data = latestDoc.data() as Map<String, dynamic>;

              final voltage = data['voltage'] ?? 0;
              final current = data['current'] ?? 0;
              final power = data['power'] ?? 0;
              final energy = data['energy'] ?? 0;

              /// 🔥 ESP32 STATUS LOGIC
              final lastTime = parseEsp32Time(latestDoc.id);
              final espStatus = getEspStatus(lastTime);

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: infoCard(
                          icon: Icons.bolt,
                          title: "Voltage",
                          value: "$voltage V",
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: infoCard(
                          icon: Icons.show_chart,
                          title: "Current",
                          value: "$current A",
                          color: Colors.tealAccent,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: infoCard(
                          icon: Icons.flash_on,
                          title: "Power",
                          value: "$power W",
                          color: Colors.yellow,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: infoCard(
                          icon: Icons.battery_charging_full,
                          title: "Energy",
                          value: "${(energy * 1000).toStringAsFixed(2)} Wh",
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Today's Consumption",
                        style: TextStyle(fontSize: 16),
                      ),
                      Text(
                        "View History",
                        style: TextStyle(color: Colors.orange),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  /// =========================
                  /// CHART
                  /// =========================
                  Container(
                    height: 180,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15161B),
                      borderRadius: BorderRadius.circular(16),
                    ),

                    child: StreamBuilder<QuerySnapshot>(
                      stream:
                          FirebaseFirestore.instance
                              .collection('energy')
                              .orderBy(FieldPath.documentId)
                              .snapshots(),

                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text(
                              "No chart data",
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }

                        final docs = snapshot.data!.docs;

                        final now = DateTime.now();
                        final todayPrefix =
                            "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";

                        List<FlSpot> spots = [];
                        double maxY = 0;
                        int index = 0;

                        for (final doc in docs) {
                          if (!doc.id.startsWith(todayPrefix)) continue;

                          final data = doc.data() as Map<String, dynamic>;
                          final energy = (data['energy'] ?? 0).toDouble();

                          spots.add(FlSpot(index.toDouble(), energy * 40));

                          if (energy > maxY) maxY = energy;
                          index++;
                        }

                        if (spots.isEmpty) {
                          return const Center(
                            child: Text(
                              "No data today",
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }

                        return AnimatedLineChart(spots: spots, maxY: maxY + 1);
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  sensorState(
                    sensorName: "SCT-013 (Current Sensor)",
                    sensorState: espStatus,
                  ),

                  const SizedBox(height: 16),

                  sensorState(
                    sensorName: "ZMPT101B (Voltage Sensor)",
                    sensorState: espStatus,
                  ),

                  const SizedBox(height: 16),

                  ///  ESP32 STATUS CARD
                  sensorState(sensorName: "ESP32", sensorState: espStatus),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          const Text("Quick Actions", style: TextStyle(fontSize: 16)),
          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              actionCard(Icons.attach_money, "Set Price", Colors.orange),
              actionCard(Icons.receipt_long, "View Bill", Colors.teal),
              actionCard(Icons.download, "Export Data", Colors.orange),
              actionCard(Icons.settings, "Settings", Colors.teal),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// =========================
  /// SENSOR CARD
  /// =========================
  static Widget sensorState({String sensorName = "", String sensorState = ""}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF15161B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.teal.withOpacity(0.2),
            child: const Icon(Icons.graphic_eq, color: Colors.teal),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sensorName),
              const SizedBox(height: 4),
              Text(
                sensorState,
                style: TextStyle(
                  color: sensorState == "Online" ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          const Row(
            children: [
              Icon(Icons.bar_chart, color: Colors.teal, size: 16),
              SizedBox(width: 4),
              Icon(Icons.bar_chart, color: Colors.teal, size: 16),
              SizedBox(width: 4),
              Icon(Icons.bar_chart, color: Colors.teal, size: 16),
            ],
          ),
        ],
      ),
    );
  }

  /// INFO CARD
  static Widget infoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF15161B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ACTION CARD
  static Widget actionCard(IconData icon, String title, Color color) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF15161B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(title),
          ],
        ),
      ),
    );
  }
}
