import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;

  const AppHeader({super.key, required this.title, this.leading, this.actions});

  static const Color brandYellow = Color(0xFFFFC107);
  static const Color ink = Color(0xFF111827);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: brandYellow,
      foregroundColor: ink,
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: ink,
        ),
      ),
      centerTitle: true,
      leading: leading,
      automaticallyImplyLeading: leading == null,
      actions: actions,
    );
  }
}
