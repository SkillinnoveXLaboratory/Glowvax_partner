import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/booking_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/earning_provider.dart';
import '../../providers/service_provider.dart';
import '../../providers/staff_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../bookings/bookings_screen.dart';
import '../staff/staff_screen.dart';
import '../earnings/earnings_screen.dart';
import '../profile/profile_screen.dart';
import '../../widgets/common/premium_bottom_nav.dart';
import '../../widgets/common/premium_background.dart';

class MainShell extends StatefulWidget {
  final int initialTab;

  const MainShell({super.key, this.initialTab = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index;
  final Set<int> _loadedTabs = {};

  final _screens = const [
    DashboardScreen(),
    BookingsScreen(),
    StaffScreen(),
    EarningsScreen(),
    ProfileScreen(),
  ];

  static const _navItems = [
    PremiumNavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      label: AppStrings.dashboard,
    ),
    PremiumNavItem(
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
      label: AppStrings.bookings,
    ),
    PremiumNavItem(
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
      label: AppStrings.staff,
    ),
    PremiumNavItem(
      icon: Icons.payments_outlined,
      activeIcon: Icons.payments_rounded,
      label: AppStrings.earnings,
    ),
    PremiumNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: AppStrings.profile,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialTab.clamp(0, _screens.length - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadTabData(_index);
    });
  }

  void _loadTabData(int index) {
    if (_loadedTabs.contains(index)) return;
    _loadedTabs.add(index);

    switch (index) {
      case 0:
        context.read<DashboardProvider>().loadStats(force: true);
        break;
      case 1:
        context.read<BookingProvider>().loadBookings(force: true);
        break;
      case 2:
        context.read<StaffProvider>().loadStaff(force: true);
        context.read<ServiceProvider>().loadServices(force: true);
        break;
      case 3:
        context.read<EarningProvider>().loadEarnings(force: true);
        break;
    }
  }

  void _onTabSelected(int index) {
    if (_index == index) return;
    setState(() => _index = index);
    _loadTabData(index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _index == 0) return;
        setState(() => _index = 0);
      },
      child: PremiumBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: IndexedStack(index: _index, children: _screens),
          bottomNavigationBar: PremiumBottomNav(
            currentIndex: _index,
            onTap: _onTabSelected,
            items: _navItems,
          ),
        ),
      ),
    );
  }
}
