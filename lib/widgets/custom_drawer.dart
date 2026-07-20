import 'package:flutter/material.dart';
import '../screens/login_screen.dart';

Drawer customDrawer(BuildContext context) {
  return Drawer(
    backgroundColor: const Color(0xFF15161B),
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        const DrawerHeader(
          decoration: BoxDecoration(color: Color(0xFF0B0C10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.orange,
                child: Icon(Icons.person, size: 30, color: Colors.black),
              ),

              SizedBox(height: 12),

              Text(
                "Demo User",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 4),

              Text(
                "demo@smartenergy.com",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),

        drawerItem(Icons.home, "Home"),
        drawerItem(Icons.history, "History"),
        drawerItem(Icons.receipt, "Billing"),
        drawerItem(Icons.notifications, "Alerts"),
        drawerItem(Icons.settings, "Settings"),

        const Divider(color: Colors.white24),

        // LOGOUT
        drawerItem(
          Icons.logout,
          "Logout",
          color: Colors.red,
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
        ),
      ],
    ),
  );
}

Widget drawerItem(
  IconData icon,
  String title, {
  Color? color,
  VoidCallback? onTap,
}) {
  return ListTile(
    leading: Icon(icon, color: color ?? Colors.white),
    title: Text(title, style: TextStyle(color: color ?? Colors.white)),
    onTap: onTap ?? () {},
  );
}
