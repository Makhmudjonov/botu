import 'package:botu_app/pages/homePage.dart';
import 'package:botu_app/pages/result_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasallik Diagnostikasi',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const HomePage(),
      onGenerateRoute: (settings) {
        if (settings.name == '/result') {
          final args = settings.arguments;
          if (args is List<String>) {
            return MaterialPageRoute(
              builder: (_) => ResultPage(selectedSymptoms: args),
            );
          }
        }
        return null;
      },
    );
  }
}
