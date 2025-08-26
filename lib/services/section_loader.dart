import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/section.dart';

class SectionLoader {
  static Future<List<Section>> loadSections() async {
    final String data = await rootBundle.loadString('assets/diseases.json');
    final List<dynamic> jsonResult = jsonDecode(data);
    return jsonResult.map((e) => Section.fromJson(e)).toList();
  }
}
