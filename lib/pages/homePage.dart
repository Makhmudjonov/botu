import 'package:botu_app/pages/statistics_page.dart';
import 'package:flutter/material.dart';
import 'symptom_selection_page.dart';
import 'history_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.teal.shade600,
          title: const Text("Kasalliklar tahlili"),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Hisoblash", icon: Icon(Icons.calculate)),
              Tab(text: "Tarix", icon: Icon(Icons.history)),
              Tab(icon: Icon(Icons.bar_chart), text: 'Statistika'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [SymptomSelectionPage(), HistoryPage(), StatisticsPage()],
        ),
      ),
    );
  }
}
