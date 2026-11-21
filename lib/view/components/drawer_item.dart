import 'package:flutter/material.dart';

class DrawerItem extends StatelessWidget {
  const DrawerItem({
    super.key,
    this.onTap,
    required this.icon,
    required this.iconFilled,
    required this.label,
    required this.isCurrent,
  });

  final VoidCallback? onTap;
  final IconData icon, iconFilled;
  final String label;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            child: AnimatedCrossFade(
              firstChild: Icon(iconFilled),
              secondChild: Icon(icon),
              crossFadeState: isCurrent
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              duration: Duration(milliseconds: 300),
            ),
          ),
        ),
        AnimatedContainer(
          duration: Duration(milliseconds: 300),
          child: Text(
            label,
            style: TextStyle(fontWeight: isCurrent ? FontWeight.w600 : null),
          ),
        ),
      ],
    );
  }
}
