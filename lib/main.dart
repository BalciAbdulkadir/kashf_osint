import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_typography.dart';
import 'core/storage/isar_manager.dart';
import 'shared/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final isar = await IsarManager.initIsar();
  
  runApp(
    ProviderScope(
      overrides: [
        isarProvider.overrideWithValue(isar),
      ],
      child: const KashfOsintApp(),
    ),
  );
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
      home: const MainScreen(),
    );
  }
}
