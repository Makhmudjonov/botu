import 'package:botu_app/pages/resultViewPage.dart';
import 'package:flutter/material.dart';
import '../models/diagnosis_result.dart';
import '../services/history_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<DiagnosisResult>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = HistoryService.loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<DiagnosisResult>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final history = snapshot.data!.reversed.toList();
          if (history.isEmpty) {
            return const Center(child: Text("Tarix bo‘sh"));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: history.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final item = history[i];

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 3,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  title: Text(
                    "Natija: ${_formatDateTime(item.timestamp)}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children:
                            item.selectedSymptoms
                                .take(3)
                                .map(
                                  (e) => Chip(
                                    label: Text(e.split("::").last),
                                    backgroundColor: Colors.teal.shade50,
                                  ),
                                )
                                .toList(),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${item.diseaseMatches.length} ta kasallik topildi",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResultViewPage(result: item),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return "${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}  ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
  }
}
