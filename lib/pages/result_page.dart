import 'package:flutter/material.dart';
import '../models/section.dart';
import '../models/diagnosis_result.dart';
import '../services/section_loader.dart';
import '../services/history_service.dart';

class ResultPage extends StatefulWidget {
  final List<String> selectedSymptoms; // "Bo‘lim::Belgi"

  const ResultPage({super.key, required this.selectedSymptoms});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  late List<String> _selected;
  late Future<List<Section>> _sectionsFuture;
  Map<String, double> _percent = {};
  Map<String, List<String>> _matched = {};
  String? _pendingDeleteKey;

  @override
  void initState() {
    super.initState();
    _selected = List<String>.from(widget.selectedSymptoms);
    _sectionsFuture = SectionLoader.loadSections();
    _recalc();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Natija"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: FutureBuilder<List<Section>>(
        future: _sectionsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final sections = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                "Tanlangan belgilar:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children:
                    _selected.map((uk) {
                      final label = uk.split('::').last;
                      final isPending = uk == _pendingDeleteKey;

                      return isPending
                          ? ActionChip(
                            label: const Text(
                              "Delete",
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.red,
                            avatar: const Icon(
                              Icons.delete,
                              color: Colors.white,
                              size: 18,
                            ),
                            onPressed: () {
                              setState(() {
                                _selected.remove(uk);
                                _pendingDeleteKey = null;
                                _recalc(sections);
                              });
                            },
                          )
                          : Chip(
                            label: Text(label),
                            backgroundColor: Colors.teal.shade100,
                            deleteIcon: const Icon(Icons.close),
                            onDeleted: () {
                              setState(() {
                                _pendingDeleteKey = uk;
                              });
                            },
                          );
                    }).toList(),
              ),
              const Divider(height: 32),
              const Text(
                "Tahminiy kasalliklar:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_percent.isEmpty)
                const Text("Hech qanday mos kasallik topilmadi."),
              ..._percent.entries.map(
                (e) => _DiseaseCard(
                  name: e.key,
                  percent: e.value,
                  chips: _matched[e.key] ?? const [],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _recalc([List<Section>? cached]) async {
    final sections = cached ?? await _sectionsFuture;
    _percent = _calculatePercent(sections, _selected);
    _matched = _matchedSymptomsMap(sections, _selected);

    // Yangilangan natijani tarixga saqlash
    HistoryService.saveResult(
      DiagnosisResult(
        timestamp: DateTime.now(),
        selectedSymptoms: _selected,
        diseaseMatches: _percent,
      ),
    );
  }

  Map<String, double> _calculatePercent(
    List<Section> sections,
    List<String> withSection,
  ) {
    if (withSection.isEmpty) return {};

    final names = withSection.map((e) => e.split('::').last).toList();
    final valuePer = 100 / names.length;

    final map = <String, double>{};
    for (final s in sections) {
      final count = s.items.where((it) => names.contains(it)).length;
      if (count > 0) map[s.name] = count * valuePer;
    }

    return map;
  }

  Map<String, List<String>> _matchedSymptomsMap(
    List<Section> sections,
    List<String> withSection,
  ) {
    final names = withSection.map((e) => e.split('::').last).toList();

    final map = <String, List<String>>{};
    for (final s in sections) {
      final matched = s.items.where((it) => names.contains(it)).toList();
      if (matched.isNotEmpty) map[s.name] = matched;
    }
    return map;
  }
}

class _DiseaseCard extends StatelessWidget {
  final String name;
  final double percent;
  final List<String> chips;

  const _DiseaseCard({
    required this.name,
    required this.percent,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    Color barColor =
        percent >= 80
            ? Colors.red
            : percent >= 50
            ? Colors.orange
            : Colors.teal;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + % number
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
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
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children:
                  chips
                      .map(
                        (sym) => Chip(
                          label: Text(sym),
                          backgroundColor: Colors.teal.shade100,
                        ),
                      )
                      .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
