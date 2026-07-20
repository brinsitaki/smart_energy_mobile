import 'dart:io';

import 'package:flutter/material.dart';
import 'package:smart_energy/screens/login_screen.dart';
import 'package:smart_energy/widgets/custom_appbar.dart';
import 'package:smart_energy/widgets/custom_drawer.dart';
import 'package:smart_energy/widgets/custom_end_drawer.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:permission_handler/permission_handler.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool notificationsEnabled = true;
  bool darkMode = true;

  /// =========================
  /// EXPORT TO EXCEL
  /// =========================
  Future<void> exportEnergyToExcel() async {
    try {
      // Request permissions
      await Permission.storage.request();
      await Permission.manageExternalStorage.request();

      final snapshot =
          await FirebaseFirestore.instance.collection('energy').get();

      final excel = Excel.createExcel();
      final Sheet sheet = excel['Energy History'];

      /// HEADER
      sheet.appendRow([
        TextCellValue("Timestamp"),
        TextCellValue("Voltage"),
        TextCellValue("Current"),
        TextCellValue("Power"),
        TextCellValue("Energy"),
      ]);

      /// DATA
      for (var doc in snapshot.docs) {
        final data = doc.data();

        sheet.appendRow([
          TextCellValue(doc.id),
          TextCellValue((data['voltage'] ?? 0).toString()),
          TextCellValue((data['current'] ?? 0).toString()),
          TextCellValue((data['power'] ?? 0).toString()),
          TextCellValue((data['energy'] ?? 0).toString()),
        ]);
      }

      /// ANDROID DOWNLOADS PATH
      Directory downloadsDir = Directory('/storage/emulated/0/Download');

      /// CREATE FILE
      final file = File('${downloadsDir.path}/energy_history.xlsx');

      /// WRITE FILE
      final bytes = excel.encode();

      if (bytes != null) {
        await file.writeAsBytes(bytes);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Excel saved to Downloads/energy_history.xlsx"),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Export failed: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),

      appBar: CustomAppBar(
        title: "Profile",
        leading: Icons.menu,
        notificationCount: 3,
      ),

      drawer: customDrawer(context),
      endDrawer: customEndDrawer(),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// =====================
          /// USER INFO
          /// =====================
          Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.orange, Colors.teal],
                  ),
                ),
                child: const Center(
                  child: Text(
                    "D",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Demo User",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                "demo@smartenergy.com",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text("PREFERENCES", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),

          sectionCard([
            switchItem(
              icon: Icons.notifications,
              title: "Notifications",
              value: notificationsEnabled,
              onChanged: (val) {
                setState(() => notificationsEnabled = val);
              },
            ),
            switchItem(
              icon: Icons.dark_mode,
              title: "Dark Mode",
              value: darkMode,
              subtitle: "Always On",
              onChanged: (val) {
                setState(() => darkMode = val);
              },
            ),
            listItem(Icons.language, "Language", trailing: "Français"),
            listItem(Icons.attach_money, "Currency", trailing: "DT"),
          ]),

          const SizedBox(height: 24),

          const Text("DATA", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),

          /// =====================
          /// EXPORT BUTTON
          /// =====================
          sectionCard([
            listItem(
              Icons.download,
              "Export History (Excel)",
              onTap: exportEnergyToExcel,
            ),
          ]),

          const SizedBox(height: 24),

          const Text("ABOUT", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),

          sectionCard([
            listItem(Icons.help_outline, "Help & Support"),
            listItem(Icons.privacy_tip_outlined, "Privacy Policy"),
            listItem(Icons.fingerprint, "App Version", trailing: "1.0.0"),
          ]),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout, color: Colors.red),
                  SizedBox(width: 8),
                  Text("Log Out", style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// =====================
  /// UI COMPONENTS
  /// =====================
  Widget sectionCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF15161B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children:
            children
                .asMap()
                .entries
                .map(
                  (entry) => Column(
                    children: [
                      entry.value,
                      if (entry.key != children.length - 1)
                        Divider(color: Colors.grey.shade800, height: 1),
                    ],
                  ),
                )
                .toList(),
      ),
    );
  }

  Widget listItem(
    IconData icon,
    String title, {
    String? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing:
          trailing != null
              ? Text(trailing, style: const TextStyle(color: Colors.grey))
              : const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: onTap ?? () {},
    );
  }

  Widget switchItem({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    String? subtitle,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle:
          subtitle != null
              ? Text(subtitle, style: const TextStyle(color: Colors.grey))
              : null,
      trailing: Switch(
        value: value,
        activeColor: Colors.orange,
        onChanged: onChanged,
      ),
    );
  }
}
