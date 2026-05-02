import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_typography.dart';
import 'features/target_recon/presentation/screens/recon_dashboard_screen.dart';

void main() {
  runApp(const ProviderScope(child: KashfOsintApp()));
}

class KashfOsintApp extends StatelessWidget {
  const KashfOsintApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kashf OSINT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: AppTypography.textTheme,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.hackerGreen,
          error: AppColors.errorRed,
          background: AppColors.background,
        ),
      ),
      home: const ReconDashboardScreen(),
    );
  }
}
