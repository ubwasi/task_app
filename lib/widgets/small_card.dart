import 'package:flutter/material.dart';
class SmallCard extends StatelessWidget {
  final String title;
  final bool isAction;
  final IconData icon;
  final double progress;
  final String taskCount;
  final VoidCallback? onTap;

  const SmallCard({
    super.key,
    required this.title,
    this.isAction = false,
    this.icon = Icons.work_outline,
    this.progress = 1.0,
    this.taskCount = "1/1 tasks",
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C23),
          borderRadius: BorderRadius.circular(9),

          border: isAction
              ? Border.all(color: Colors.white.withOpacity(0.05))
              : null,
        ),
        child: isAction
            ? Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF7B78FF),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: const Color(0xFF7B78FF), size: 22),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "${(progress * 100).toInt()}% Complete",
                    style: const TextStyle(
                      color: Color(0xFF7B78FF),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF7B78FF),
                      ),
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height:2),
                  Text(
                    taskCount,
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ],
              ),
      ),
    );
  }
}
