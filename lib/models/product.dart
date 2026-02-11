import 'package:hive_flutter/adapters.dart';
import 'package:hive/hive.dart';

part 'product.g.dart';

Product getProductFromJson(Map<String, dynamic> str) => Product.fromJson(str);

Map<String, dynamic> productToJson(Product data) => (data.toJson());

@HiveType(typeId: 0)
class Product extends HiveObject {
  // int id = -1, qty = 0, stock = 0;
  // String name = '', dealer = '', category = '';
  // double retailPrice = 0.0, mrp = 0.0;
  // DateTime restocked = DateTime.now();
  // bool includeVat = true;

  @HiveField(0)
  int id = -1;

  @HiveField(1)
  int qty = 0;

  @HiveField(2)
  int stock = 0;

  @HiveField(3)
  String name = '';

  @HiveField(4)
  String dealer = '';

  @HiveField(5)
  String category = '';

  @HiveField(6)
  double retailPrice = 0.0;

  @HiveField(7)
  double mrp = 0.0;

  @HiveField(8)
  DateTime restocked = DateTime.now();

  @HiveField(9)
  bool includeVat = true;

  Product({
    required this.id,
    required this.qty,
    required this.stock,
    required this.name,
    required this.dealer,
    required this.category,
    required this.retailPrice,
    required this.mrp,
    required this.includeVat,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    qty = 0;
    stock = json['stock'];
    name = json['name'];
    dealer = json['dealer'] ?? '';
    category = json['type'] ?? '';
    retailPrice = double.parse(json['retail'].toString());
    mrp = double.parse(json['mrp'].toString());
    includeVat = (json['VAT'] ?? false);
  }

  Map<String, dynamic> toJson() {
    final product = <String, dynamic>{};

    product['name'] = name.toString();
    product['retail'] = retailPrice.toString();
    product['mrp'] = mrp.toString();
    product['stock'] = stock.toString();
    product['dealer'] = dealer.toString();
    product['type'] = category.toString();
    product['VAT'] = includeVat.toString();

    return product;
  }
}
