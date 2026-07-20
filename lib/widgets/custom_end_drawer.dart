import 'package:flutter/material.dart';

Drawer customEndDrawer() {
  return Drawer(
    backgroundColor: const Color(0xFF15161B),
    child: ListView(
      children: const [
        ListTile(title: Text("Notifications", style: TextStyle(fontSize: 18))),
        Divider(),
        ListTile(
          leading: Icon(Icons.warning, color: Colors.orange),
          title: Text("High voltage detected"),
        ),
        ListTile(
          leading: Icon(Icons.bolt, color: Colors.teal),
          title: Text("Device connected"),
        ),
      ],
    ),
  );
}
