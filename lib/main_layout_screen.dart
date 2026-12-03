import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/home/screens/home_screen.dart';
import 'package:gov_ease/features/my_bookings/screens/my_bookings_screen.dart';
import 'package:gov_ease/features/notifications_and_profile/profile/screens/profile_screen.dart';
import 'package:gov_ease/features/services/screens/services_catalog_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  final int initialIndex;

  const MainLayoutScreen({super.key, this.initialIndex = 3});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  late int _currentIndex = widget.initialIndex;

  late final List<Widget> _screens = [
    const ProfileScreen(),
    MyBookingsScreen(onNewBooking: () => setState(() => _currentIndex = 2)),
    const ServicesCatalogScreen(),
    HomeScreen(
      onOpenServices: () => setState(() => _currentIndex = 2),
      onOpenBookings: () => setState(() => _currentIndex = 1),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1.0)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.person_outline_rounded,
                  label: 'حسابي',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.confirmation_number_outlined,
                  label: 'حجوزاتي',
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.grid_view_rounded,
                  label: 'الخدمات',
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.home_rounded,
                  label: 'الرئيسية',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = _currentIndex == index;
    const Color activeColor = AppColors.actionBlue;
    const Color inactiveColor = Color(0xFF64748B);

    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 3,
            width: 28,
            decoration: BoxDecoration(
              color: isSelected ? activeColor : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 6),

          Icon(icon, size: 24, color: isSelected ? activeColor : inactiveColor),
          const SizedBox(height: 4),

          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? activeColor : inactiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
