class Section {
  final String name;
  final List<String> items;

  Section({required this.name, required this.items});

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(name: json['name'], items: List<String>.from(json['items']));
  }
}
