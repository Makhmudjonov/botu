import 'package:flutter/material.dart';
import '../models/section.dart';
import '../services/section_loader.dart';

class SymptomSelectionPage extends StatefulWidget {
  const SymptomSelectionPage({super.key});

  @override
  State<SymptomSelectionPage> createState() => _SymptomSelectionPageState();
}

class _SymptomSelectionPageState extends State<SymptomSelectionPage> {
  late Future<List<Section>> _sectionsFuture;
  final List<String> selectedSymptoms = [];
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _sectionsFuture = SectionLoader.loadSections();
    searchController.addListener(() {
      setState(() => searchQuery = searchController.text.toLowerCase());
    });
  }

  void _toggle(String sectionName, String symptom) {
    final key = '$sectionName::$symptom';
    setState(() {
      selectedSymptoms.contains(key)
          ? selectedSymptoms.remove(key)
          : selectedSymptoms.add(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Belgilarni tanlang'),
      //   backgroundColor: Colors.teal,
      //   centerTitle: true,
      // ),
      body: FutureBuilder<List<Section>>(
        future: _sectionsFuture,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final sections = snap.data!;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Belgi qidiring…',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: sections.length,
                  itemBuilder: (context, idx) {
                    final section = sections[idx];
                    // Qidiruvga mos belgilarni filtrlaymiz
                    final items =
                        section.items
                            .where(
                              (it) => it.toLowerCase().contains(searchQuery),
                            )
                            .toList();
                    if (items.isEmpty) return const SizedBox.shrink();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              section.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const Divider(),
                            ...items.map((symptom) {
                              final key = '${section.name}::$symptom';
                              final selected = selectedSymptoms.contains(key);
                              return CheckboxListTile(
                                dense: true,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: selected,
                                onChanged:
                                    (_) => _toggle(section.name, symptom),
                                title: Text(
                                  symptom,
                                  style: TextStyle(
                                    fontWeight:
                                        selected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                  ),
                                ),
                                activeColor: Colors.teal,
                                contentPadding: EdgeInsets.zero,
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8),
        child: ElevatedButton.icon(
          onPressed: () {
            if (selectedSymptoms.isNotEmpty) {
              final payload = List<String>.from(selectedSymptoms);
              setState(() => selectedSymptoms.clear());
              Navigator.pushNamed(context, '/result', arguments: payload);
            }
          },
          icon: const Icon(Icons.calculate),
          label: const Text('Natijani hisoblash'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
