import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/history_entry.dart';
import '../providers/history_notifier.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  String _formatDate(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.day)}-${two(t.month)}-${t.year} ${two(t.hour)}:${two(t.minute)}';
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Geçmişi sil'),
        content: const Text(
          'Cihazdaki tüm sorgu geçmişi kalıcı olarak silinecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Sil',
              style: TextStyle(color: AppColors.errorRed),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(historyNotifierProvider.notifier).clearHistory();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(historyNotifierProvider);
    final hasItems = historyState.valueOrNull?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kashf OSINT - History Vault'),
        backgroundColor: AppColors.background,
        actions: [
          if (hasItems)
            IconButton(
              tooltip: 'Geçmişi sil',
              icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
              onPressed: () => _confirmClear(context, ref),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: AppColors.hackerGreen, height: 2.0),
        ),
      ),
      body: historyState.when(
        data: (historyList) {
          if (historyList.isEmpty) {
            return const Center(
              child: Text(
                'Henüz geçmiş kaydı bulunmamaktadır.',
                style: TextStyle(color: Colors.white54),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: historyList.length,
            itemBuilder: (context, index) =>
                _HistoryTile(item: historyList[index], date: _formatDate(historyList[index].timestamp)),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.hackerGreen),
        ),
        error: (e, _) => Center(
          child: Text(
            e.toString(),
            style: const TextStyle(color: AppColors.errorRed),
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HistoryEntry item;
  final String date;

  const _HistoryTile({required this.item, required this.date});

  @override
  Widget build(BuildContext context) {
    final color = item.isThreatFound ? AppColors.errorRed : AppColors.hackerGreen;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 2,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '[${item.type.toUpperCase()}]',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
              Text(
                date,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '> Hedef: ${item.target}',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            '> Sonuç: ${item.resultSummary}',
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }
}
