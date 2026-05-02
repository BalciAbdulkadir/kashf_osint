import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/recon_entity.dart';

class ReconResultCard extends StatelessWidget {
  final ReconEntity entity;

  const ReconResultCard({super.key, required this.entity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.hackerGreen, width: 2),
        borderRadius: BorderRadius.zero, // Köşeli hatlar
        boxShadow: const [
          BoxShadow(
            color: AppColors.hackerGreen,
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow('TARGET IP', entity.ip),
          const SizedBox(height: 8),
          _buildRow('COUNTRY', entity.country),
          const SizedBox(height: 8),
          _buildRow('CITY', entity.city),
          const SizedBox(height: 8),
          _buildRow('ISP', entity.isp),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '> $label: ',
          style: const TextStyle(
            color: AppColors.hackerGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
