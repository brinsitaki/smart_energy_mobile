import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:smart_energy/widgets/custom_appbar.dart';
import 'package:smart_energy/widgets/custom_drawer.dart';
import 'package:smart_energy/widgets/custom_end_drawer.dart';

enum HistoryFilter { day, week, month, year }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime selectedDate = DateTime.now();

  HistoryFilter selectedFilter = HistoryFilter.day;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),

      appBar: CustomAppBar(
        title: "History",
        leading: Icons.menu,
        notificationCount: 3,
      ),

      drawer: customDrawer(context),

      endDrawer: customEndDrawer(),

      /// BODY
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('energy')
                .orderBy(FieldPath.documentId)
                .snapshots(),

        builder: (context, snapshot) {
          /// LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          /// ERROR
          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          /// EMPTY
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No history found",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          /// FILTERED DATA
          List<QueryDocumentSnapshot> filtered = [];

          for (final doc in docs) {
            final id = doc.id;

            /// FORMAT:
            /// 20260508093213

            final year = int.parse(id.substring(0, 4));

            final month = int.parse(id.substring(4, 6));

            final day = int.parse(id.substring(6, 8));

            final hour = int.parse(id.substring(8, 10));

            final minute = int.parse(id.substring(10, 12));

            final second = int.parse(id.substring(12, 14));

            final docDate = DateTime(year, month, day, hour, minute, second);

            bool include = false;

            switch (selectedFilter) {
              /// DAY
              case HistoryFilter.day:
                include =
                    docDate.year == selectedDate.year &&
                    docDate.month == selectedDate.month &&
                    docDate.day == selectedDate.day;
                break;

              /// WEEK
              case HistoryFilter.week:
                final startOfWeek = selectedDate.subtract(
                  Duration(days: selectedDate.weekday - 1),
                );

                final endOfWeek = startOfWeek.add(const Duration(days: 6));

                include =
                    docDate.isAfter(
                      startOfWeek.subtract(const Duration(seconds: 1)),
                    ) &&
                    docDate.isBefore(endOfWeek.add(const Duration(days: 1)));

                break;

              /// MONTH
              case HistoryFilter.month:
                include =
                    docDate.year == selectedDate.year &&
                    docDate.month == selectedDate.month;
                break;

              /// YEAR
              case HistoryFilter.year:
                include = docDate.year == selectedDate.year;
                break;
            }

            if (include) {
              filtered.add(doc);
            }
          }

          /// SORT ASCENDING
          filtered.sort((a, b) => a.id.compareTo(b.id));

          /// CHART DATA
          List<FlSpot> powerSpots = [];

          List<FlSpot> energySpots = [];

          double maxY = 0;

          double totalVoltage = 0;

          double totalCurrent = 0;

          double peakPower = 0;

          double lowestPower = double.infinity;

          String peakTime = "--:--";

          String lowestTime = "--:--";

          for (int i = 0; i < filtered.length; i++) {
            final data = filtered[i].data() as Map<String, dynamic>;

            final power = (data['power'] ?? 0).toDouble();

            final energy = (data['energy'] ?? 0).toDouble();

            final voltage = (data['voltage'] ?? 0).toDouble();

            final current = (data['current'] ?? 0).toDouble();

            final id = filtered[i].id;

            final hour = id.substring(8, 10);

            final minute = id.substring(10, 12);

            final time = "$hour:$minute";

            /// CHART
            powerSpots.add(FlSpot(i.toDouble(), power));

            energySpots.add(FlSpot(i.toDouble(), energy * 1000));

            /// MAX Y
            if (power > maxY) {
              maxY = power;
            }

            /// STATS
            totalVoltage += voltage;

            totalCurrent += current;

            if (power > peakPower) {
              peakPower = power;
              peakTime = time;
            }

            if (power < lowestPower) {
              lowestPower = power;
              lowestTime = time;
            }
          }

          /// AVG
          final avgVoltage =
              filtered.isEmpty ? 0 : totalVoltage / filtered.length;

          final avgCurrent =
              filtered.isEmpty ? 0 : totalCurrent / filtered.length;

          return ListView(
            padding: const EdgeInsets.all(16),

            children: [
              /// DATE SWITCHER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        switch (selectedFilter) {
                          case HistoryFilter.day:
                            selectedDate = selectedDate.subtract(
                              const Duration(days: 1),
                            );
                            break;

                          case HistoryFilter.week:
                            selectedDate = selectedDate.subtract(
                              const Duration(days: 7),
                            );
                            break;

                          case HistoryFilter.month:
                            selectedDate = DateTime(
                              selectedDate.year,
                              selectedDate.month - 1,
                              selectedDate.day,
                            );
                            break;

                          case HistoryFilter.year:
                            selectedDate = DateTime(
                              selectedDate.year - 1,
                              selectedDate.month,
                              selectedDate.day,
                            );
                            break;
                        }
                      });
                    },

                    icon: const Icon(Icons.arrow_back_ios, size: 16),
                  ),

                  Text(switch (selectedFilter) {
                    HistoryFilter.day =>
                      "${selectedDate.day.toString().padLeft(2, '0')}/"
                          "${selectedDate.month.toString().padLeft(2, '0')}/"
                          "${selectedDate.year}",

                    HistoryFilter.week =>
                      "Week of "
                          "${selectedDate.day.toString().padLeft(2, '0')}/"
                          "${selectedDate.month.toString().padLeft(2, '0')}",

                    HistoryFilter.month =>
                      "${selectedDate.month.toString().padLeft(2, '0')}/"
                          "${selectedDate.year}",

                    HistoryFilter.year => "${selectedDate.year}",
                  }),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        switch (selectedFilter) {
                          case HistoryFilter.day:
                            selectedDate = selectedDate.add(
                              const Duration(days: 1),
                            );
                            break;

                          case HistoryFilter.week:
                            selectedDate = selectedDate.add(
                              const Duration(days: 7),
                            );
                            break;

                          case HistoryFilter.month:
                            selectedDate = DateTime(
                              selectedDate.year,
                              selectedDate.month + 1,
                              selectedDate.day,
                            );
                            break;

                          case HistoryFilter.year:
                            selectedDate = DateTime(
                              selectedDate.year + 1,
                              selectedDate.month,
                              selectedDate.day,
                            );
                            break;
                        }
                      });
                    },

                    icon: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              /// FILTER CHIPS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedFilter = HistoryFilter.day;
                      });
                    },

                    child: filterChip(
                      "Day",
                      selectedFilter == HistoryFilter.day,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedFilter = HistoryFilter.week;
                      });
                    },

                    child: filterChip(
                      "Week",
                      selectedFilter == HistoryFilter.week,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedFilter = HistoryFilter.month;
                      });
                    },

                    child: filterChip(
                      "Month",
                      selectedFilter == HistoryFilter.month,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedFilter = HistoryFilter.year;
                      });
                    },

                    child: filterChip(
                      "Year",
                      selectedFilter == HistoryFilter.year,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// CHART CARD
              Container(
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: const Color(0xFF15161B),
                  borderRadius: BorderRadius.circular(16),
                ),

                child: SizedBox(
                  height: 240,

                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 1200),

                    tween: Tween(begin: 0, end: 1),

                    curve: Curves.easeOut,

                    builder: (context, value, _) {
                      return LineChart(
                        LineChartData(
                          minY: 0,

                          maxY: maxY + 100,

                          gridData: FlGridData(show: true),

                          borderData: FlBorderData(show: false),

                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 42,
                              ),
                            ),

                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,

                                interval:
                                    selectedFilter == HistoryFilter.year
                                        ? 30
                                        : selectedFilter == HistoryFilter.month
                                        ? 10
                                        : 5,

                                getTitlesWidget: (valueX, meta) {
                                  int index = valueX.toInt();

                                  if (index >= filtered.length) {
                                    return const SizedBox();
                                  }

                                  final id = filtered[index].id;

                                  final hour = id.substring(8, 10);

                                  final minute = id.substring(10, 12);

                                  final day = id.substring(6, 8);

                                  final month = id.substring(4, 6);

                                  String label = "";

                                  switch (selectedFilter) {
                                    case HistoryFilter.day:
                                      label = "$hour:$minute";
                                      break;

                                    case HistoryFilter.week:
                                      label = "$day/$month";
                                      break;

                                    case HistoryFilter.month:
                                      label = "$day/$month";
                                      break;

                                    case HistoryFilter.year:
                                      label = month;
                                      break;
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),

                                    child: Text(
                                      label,

                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),

                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),

                          lineBarsData: [
                            /// POWER
                            LineChartBarData(
                              spots:
                                  powerSpots
                                      .map((e) => FlSpot(e.x, e.y * value))
                                      .toList(),

                              isCurved: true,

                              color: Colors.orange,

                              barWidth: 3,

                              dotData: FlDotData(show: false),

                              belowBarData: BarAreaData(
                                show: true,

                                color: Colors.orange.withOpacity(0.2 * value),
                              ),
                            ),

                            /// ENERGY
                            LineChartBarData(
                              spots:
                                  energySpots
                                      .map((e) => FlSpot(e.x, e.y * value))
                                      .toList(),

                              isCurved: true,

                              color: Colors.teal,

                              barWidth: 2,

                              dotData: FlDotData(show: false),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// STATS
              Row(
                children: [
                  Expanded(
                    child: statCard(
                      "Peak Usage",
                      "${peakPower.toStringAsFixed(1)} W",
                      peakTime,
                      Colors.red,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: statCard(
                      "Lowest Usage",
                      "${lowestPower.toStringAsFixed(1)} W",
                      lowestTime,
                      Colors.teal,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: statCard(
                      "Avg Voltage",
                      "${avgVoltage.toStringAsFixed(1)} V",
                      "",
                      Colors.orange,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: statCard(
                      "Avg Current",
                      "${avgCurrent.toStringAsFixed(2)} A",
                      "",
                      Colors.teal,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// RECENT READINGS
              const Text(
                "Recent Readings",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              ...filtered.reversed.take(20).map((doc) {
                final data = doc.data() as Map<String, dynamic>;

                final power = data['power'] ?? 0;

                final voltage = data['voltage'] ?? 0;

                final current = data['current'] ?? 0;

                final energy = data['energy'] ?? 0;

                final id = doc.id;

                final hour = id.substring(8, 10);

                final minute = id.substring(10, 12);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),

                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: const Color(0xFF15161B),

                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.orange.withOpacity(0.2),

                        child: const Icon(Icons.flash_on, color: Colors.orange),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              "$hour:$minute",

                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "Voltage: $voltage V | Current: $current A",

                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,

                        children: [
                          Text(
                            "${power.toString()} W",

                            style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            "${(energy * 1000).toStringAsFixed(2)} Wh",

                            style: const TextStyle(
                              color: Colors.teal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  /// FILTER CHIP
  static Widget filterChip(String text, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      decoration: BoxDecoration(
        color: selected ? Colors.orange : Colors.transparent,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: Colors.grey.shade800),
      ),

      child: Text(text),
    );
  }

  /// STAT CARD
  static Widget statCard(String title, String value, String time, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFF15161B),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),

          const SizedBox(height: 6),

          Text(
            value,

            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),

          if (time.isNotEmpty)
            Text(time, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
