import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/history_service.dart';
import '../models/diagnosis_result.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _calcStats();
  }

  Future<Map<String, dynamic>> _calcStats() async {
    final history = await HistoryService.loadHistory();
    final Map<String, int> diseaseCounts = {};
    final Map<String, int> symptomCounts = {};

    for (final result in history) {
      for (final entry in result.diseaseMatches.entries) {
        if (entry.value >= 50) {
          diseaseCounts[entry.key] = (diseaseCounts[entry.key] ?? 0) + 1;
        }
      }

      for (final item in result.selectedSymptoms) {
        final name = item.split('::').last;
        symptomCounts[name] = (symptomCounts[name] ?? 0) + 1;
      }
    }

    return {'diseases': diseaseCounts, 'symptoms': symptomCounts};
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final diseaseCounts = Map<String, int>.from(snapshot.data!['diseases']);
        final symptomCounts = Map<String, int>.from(snapshot.data!['symptoms']);

        if (diseaseCounts.isEmpty && symptomCounts.isEmpty) {
          return const Center(child: Text("Statistik ma’lumotlar topilmadi."));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              "📊 Tashxis statistikasi",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (diseaseCounts.isNotEmpty)
              _buildPieChart(diseaseCounts, Colors.teal)
            else
              const Text("Tashxis statistikasi mavjud emas."),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }

  Widget _buildPieChart(Map<String, int> data, Color baseColor) {
    final total = data.values.fold<int>(0, (a, b) => a + b);
    final sorted =
        data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    final int maxItems = sorted.length;
    final double minRadius = 60;
    final double maxRadius = 90;

    final List<PieChartSectionData> sections = [];

    for (int i = 0; i < maxItems; i++) {
      final e = sorted[i];
      final percent = (e.value / total) * 100;

      final color = baseColor.withOpacity(0.4 + 0.6 * (1 - i / maxItems));

      final radius = maxRadius - ((maxRadius - minRadius) * (i / maxItems));

      sections.add(
        PieChartSectionData(
          value: percent,
          title: "${e.key}\n${percent.toStringAsFixed(1)}%",
          radius: radius,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          color: color,
        ),
      );
    }

    return SizedBox(
      height: 340,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 0,
          sectionsSpace: 2,
        ),
      ),
    );
  }
}
