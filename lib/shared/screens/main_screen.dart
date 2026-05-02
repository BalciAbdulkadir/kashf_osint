import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../features/target_recon/presentation/screens/recon_dashboard_screen.dart';
import '../../features/threat_intel/presentation/screens/threat_dashboard_screen.dart';
import '../../features/audit_vault/presentation/screens/history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ReconDashboardScreen(),
    const ThreatDashboardScreen(),
    const HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.hackerGreen, width: 2)),
        ),
        child: BottomNavigationBar(
          backgroundColor: AppColors.background,
          selectedItemColor: AppColors.hackerGreen,
          unselectedItemColor: Colors.white54,
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.radar),
              label: 'Recon',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.security),
              label: 'Threat Intel',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),
          ],
        ),
      ),
    );
  }
}
