import 'dart:convert';

Category getCategoryFromJson(Map<String, dynamic> str) =>
    Category.fromJson(str);

String categoryToJson(Category data) => json.encode(data.toJson());

class Category {
  int id = -1;
  String name = '';

  Category({required this.id, required this.name});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final category = <String, dynamic>{};

    category['id'] = id;
    category['name'] = name;

    return category;
  }
}
