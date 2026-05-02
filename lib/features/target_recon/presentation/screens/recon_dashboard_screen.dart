import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/recon_notifier.dart';
import '../widgets/recon_result_card.dart';

class ReconDashboardScreen extends ConsumerStatefulWidget {
  const ReconDashboardScreen({super.key});

  @override
  ConsumerState<ReconDashboardScreen> createState() =>
      _ReconDashboardScreenState();
}

class _ReconDashboardScreenState extends ConsumerState<ReconDashboardScreen> {
  final TextEditingController _controller = TextEditingController();

  void _search() {
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      ref.read(reconNotifierProvider.notifier).fetchReconData(query);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reconState = ref.watch(reconNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kashf OSINT - Recon'),
        backgroundColor: AppColors.background,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: AppColors.hackerGreen, height: 2.0),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: AppColors.hackerGreen),
                    cursorColor: AppColors.hackerGreen,
                    decoration: const InputDecoration(
                      hintText: 'IP veya Domain girin...',
                      hintStyle: TextStyle(color: Colors.white54),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.hackerGreen),
                        borderRadius: BorderRadius.zero,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: AppColors.hackerGreen,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.zero,
                      ),
                      filled: true,
                      fillColor: Colors.black,
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _search,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.background,
                    side: const BorderSide(color: AppColors.hackerGreen),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                  ),
                  child: const Text(
                    'TARA',
                    style: TextStyle(
                      color: AppColors.hackerGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: reconState.when(
                data: (entity) {
                  if (entity == null) {
                    return const Center(
                      child: Text(
                        'Arama yapmak için bir IP veya Domain girin.',
                        style: TextStyle(color: Colors.white54),
                      ),
                    );
                  }
                  return ReconResultCard(entity: entity);
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.hackerGreen,
                  ),
                ),
                error: (error, _) => Center(
                  child: Text(
                    error.toString(),
                    style: const TextStyle(color: AppColors.errorRed),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
