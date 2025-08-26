class DiagnosisResult {
  final DateTime timestamp;
  final List<String> selectedSymptoms;
  final Map<String, double> diseaseMatches;

  DiagnosisResult({
    required this.timestamp,
    required this.selectedSymptoms,
    required this.diseaseMatches,
  });

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'selectedSymptoms': selectedSymptoms,
    'diseaseMatches': diseaseMatches,
  };

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    return DiagnosisResult(
      timestamp: DateTime.parse(json['timestamp']),
      selectedSymptoms: List<String>.from(json['selectedSymptoms']),
      diseaseMatches: Map<String, double>.from(json['diseaseMatches']),
    );
  }
}
