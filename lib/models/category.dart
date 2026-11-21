import 'dart:convert';

Category getCategoryFromJson(Map<String, dynamic> str) =>
    Category.fromJson(str);

String categoryToJson(Category data) => json.encode(data.toJson());

class Category {
  int id = -1;
  String name = '', svg = '';
  bool show = true;

  Category({
    required this.id,
    required this.name,
    required this.svg,
    required this.show,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    svg = json['svg_link'];
    show = json['show'];
  }

  Map<String, dynamic> toJson() {
    final category = <String, dynamic>{};

    category['id'] = id;
    category['name'] = name;
    category['svg_link'] = svg;
    category['show'] = show;

    return category;
  }
}
