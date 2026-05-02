import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/history_notifier.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında güncel veriyi çek
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(historyNotifierProvider.notifier).refreshHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyState = ref.watch(historyNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kashf OSINT - History Vault'),
        backgroundColor: AppColors.background,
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
            itemBuilder: (context, index) {
              final item = historyList[index];
              final color = item.isThreatFound ? AppColors.errorRed : AppColors.hackerGreen;
              final dateStr = '${item.timestamp.day.toString().padLeft(2, '0')}-${item.timestamp.month.toString().padLeft(2, '0')}-${item.timestamp.year} ${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}';
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border(left: BorderSide(color: color, width: 4)),
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.2), blurRadius: 2, spreadRadius: 1),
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
                          dateStr,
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
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.hackerGreen)),
        error: (e, _) => Center(child: Text(e.toString(), style: const TextStyle(color: AppColors.errorRed))),
      ),
    );
  }
}
