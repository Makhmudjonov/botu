import 'package:flutter/material.dart';
import '../models/diagnosis_result.dart';

class ResultViewPage extends StatelessWidget {
  final DiagnosisResult result;

  const ResultViewPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final selected = result.selectedSymptoms.map((e) => e.split("::").last).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Saqlangan natija"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Belgilar:",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: selected
                .map((name) => Chip(
                      label: Text(name),
                      backgroundColor: Colors.teal.shade100,
                    ))
                .toList(),
          ),
          const Divider(height: 32),
          const Text(
            "Tahminiy kasalliklar:",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...result.diseaseMatches.entries.map((e) {
            final name = e.key;
            final percent = e.value;
            final barColor = percent >= 80
                ? Colors.red
                : percent >= 50
                    ? Colors.orange
                    : Colors.teal;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // nom + foiz
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 17),
                          ),
                        ),
                        Text(
                          "${percent.toStringAsFixed(1)}%",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: barColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 8,
                      backgroundColor: Colors.grey[300],
                      color: barColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      percent >= 80
                          ? "Yuqori ehtimol"
                          : percent >= 50
                              ? "O‘rtacha ehtimol"
                              : "Past ehtimol",
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
