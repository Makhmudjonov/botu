import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/section.dart';

class SectionLoader {
  static Future<List<Section>> loadSections() async {
    final String jsonString = await rootBundle.loadString('assets/data.json');
    final List<dynamic> jsonData = json.decode(jsonString);

    return jsonData.map((e) => Section.fromJson(e)).toList();
  }
}
