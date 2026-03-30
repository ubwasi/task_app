import 'package:flutter/material.dart';

class AddGroup extends StatelessWidget {
  final String title;
  final Icon icon;
  final VoidCallback onTap;

  AddGroup({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 8),
            Text(title,style: TextStyle(fontSize: 16,color: Colors.white),),
          ],
        ),
      ),
    );
  }
}