import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/threat_notifier.dart';
import '../widgets/pwned_result_card.dart';
import '../widgets/malware_result_card.dart';

class ThreatDashboardScreen extends ConsumerStatefulWidget {
  const ThreatDashboardScreen({super.key});

  @override
  ConsumerState<ThreatDashboardScreen> createState() => _ThreatDashboardScreenState();
}

class _ThreatDashboardScreenState extends ConsumerState<ThreatDashboardScreen> {
  final TextEditingController _pwnedController = TextEditingController();
  final TextEditingController _malwareController = TextEditingController();

  void _searchPwned() {
    final email = _pwnedController.text.trim();
    if (email.isNotEmpty) {
      ref.read(pwnedNotifierProvider.notifier).checkPwned(email);
    }
  }

  void _scanMalware() {
    final url = _malwareController.text.trim();
    if (url.isNotEmpty) {
      ref.read(malwareNotifierProvider.notifier).scanUrl(url);
    }
  }

  @override
  void dispose() {
    _pwnedController.dispose();
    _malwareController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pwnedState = ref.watch(pwnedNotifierProvider);
    final malwareState = ref.watch(malwareNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kashf OSINT - Threat Intel'),
        backgroundColor: AppColors.background,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: AppColors.hackerGreen, height: 2.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '// Veri Sızıntısı Taraması (XposedOrNot)',
              style: TextStyle(color: AppColors.hackerGreen, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildInputRow(_pwnedController, 'Email adresi girin...', _searchPwned),
            const SizedBox(height: 16),
            pwnedState.when(
              data: (entity) => entity != null ? PwnedResultCard(entity: entity) : const SizedBox(),
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.hackerGreen)),
              error: (e, _) => Text(e.toString(), style: const TextStyle(color: AppColors.errorRed)),
            ),
            const Divider(color: AppColors.hackerGreen, height: 48),
            const Text(
              '// URL / Alan Adı Taraması (VirusTotal)',
              style: TextStyle(color: AppColors.hackerGreen, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildInputRow(_malwareController, 'URL veya alan adı girin...', _scanMalware),
            const SizedBox(height: 16),
            malwareState.when(
              data: (entity) => entity != null ? MalwareResultCard(entity: entity) : const SizedBox(),
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.hackerGreen)),
              error: (e, _) => Text(e.toString(), style: const TextStyle(color: AppColors.errorRed)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow(TextEditingController controller, String hint, VoidCallback onPressed) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(color: AppColors.hackerGreen),
            cursorColor: AppColors.hackerGreen,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white54),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.hackerGreen),
                borderRadius: BorderRadius.zero,
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.hackerGreen, width: 2),
                borderRadius: BorderRadius.zero,
              ),
              filled: true,
              fillColor: Colors.black,
            ),
            onSubmitted: (_) => onPressed(),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.background,
            side: const BorderSide(color: AppColors.hackerGreen),
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          ),
          child: const Text('TARA', style: TextStyle(color: AppColors.hackerGreen, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
