import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/pwned_entity.dart';

class PwnedResultCard extends StatelessWidget {
  final PwnedEntity entity;

  const PwnedResultCard({super.key, required this.entity});

  @override
  Widget build(BuildContext context) {
    final isSafe = !entity.isPwned;
    final color = isSafe ? AppColors.hackerGreen : AppColors.errorRed;
    final title = isSafe ? 'GÜVENLİ (Sızıntı Bulunamadı)' : 'TEHLİKE (Sızıntı Bulundu!)';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.zero,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '> DURUM: $title',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '> EMAIL: ${entity.email}',
            style: const TextStyle(color: Colors.white),
          ),
          if (!isSafe) ...[
            const SizedBox(height: 8),
            const Text(
              '> ETKİLENEN PLATFORMLAR:',
              style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            ...entity.breaches.map(
              (b) => Text('  - $b', style: const TextStyle(color: Colors.white70)),
            ),
          ],
          const SizedBox(height: 8),
          const Text(
            '> KAYNAK: XposedOrNot (xposedornot.com)',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
