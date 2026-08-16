import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../screens/dashboard_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/announcements_screen.dart';
import '../screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  static const _screens = [
    DashboardScreen(),
    AttendanceScreen(),
    AnnouncementsScreen(),
    ProfileScreen(),
  ];

  static const _tabs = [
    (label: 'الرئيسية',      icon: Icons.home_outlined,          active: Icons.home),
    (label: 'سجل الحضور',    icon: Icons.calendar_today_outlined, active: Icons.calendar_today),
    (label: 'الإعلانات',     icon: Icons.notifications_none,      active: Icons.notifications),
    (label: 'الملف الشخصي', icon: Icons.person_outline,          active: Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, -4))],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final isActive = _index == i;
                final tab = _tabs[i];
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _index = i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(isActive ? tab.active : tab.icon,
                            color: isActive ? AppColors.gold : Colors.white38, size: 22),
                        const SizedBox(height: 3),
                        Text(tab.label,
                            style: AppText.cairo(
                                size: 10,
                                weight: FontWeight.w600,
                                color: isActive ? AppColors.gold : Colors.white38)),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}