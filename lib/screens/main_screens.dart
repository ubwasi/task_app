import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task/chatbot_screens/ai_screen.dart';
import 'package:task/screens/calendar_screen.dart';
import 'package:task/screens/home_screens.dart';
import 'package:task/screens/money_screen.dart';
import 'package:task/screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomeScreen(),
    TaskCalendarScreen(),
    MoneyScreen(),
    AiScreen(),
    ProfileScreen()
  ];

  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Exit App", style: TextStyle(color: Colors.white, fontSize: 18)),
        content: const Text("Are you sure you want to exit?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("No", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Yes", style: TextStyle(color: Color(0xFF7B78FF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          final shouldPop = await _showExitDialog(context);
          if (shouldPop && context.mounted) {
            SystemNavigator.pop();
          }},
      child: Scaffold(
        backgroundColor: const Color(0XFF0E192B),
        body: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
        bottomNavigationBar: Container(
          height: 85,
          padding: const EdgeInsets.only(top: 10),
          decoration: const BoxDecoration(
            color: Color(0xFF0F0F12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_filled, 0),
                  _buildNavItem(Icons.calendar_month_outlined, 1),
                  _buildNavItem(Icons.attach_money_rounded, 2),
                  _buildNavItem(Icons.auto_awesome_outlined, 3),
                  _buildNavItem(Icons.grid_view_rounded, 4),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildNavItem(IconData icon, int index) {
    bool isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF7B78FF) : Colors.grey.withOpacity(0.6),
            size: 28,
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 3,
            width: isSelected ? 20 : 0,
            decoration: BoxDecoration(
              color: const Color(0xFF7B78FF),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ],
      ),
    );
  }
}