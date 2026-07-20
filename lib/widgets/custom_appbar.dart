import 'package:flutter/material.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final IconData leading;
  final int notificationCount;

  const CustomAppBar({
    super.key,
    required this.title,
    required this.leading,
    required this.notificationCount,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF15161B),
      elevation: 0,
      centerTitle: true,

      title: Text(widget.title),

      /// OPEN DRAWER
      leading: IconButton(
        icon: Icon(widget.leading),
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
      ),

      actions: [
        Stack(
          children: [
            /// NOTIFICATION BUTTON
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),

            if (widget.notificationCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${widget.notificationCount}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
