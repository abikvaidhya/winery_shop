import 'package:hive_flutter/adapters.dart';
import 'package:hive/hive.dart';

part 'product.g.dart';

Product getProductFromJson(Map<String, dynamic> str) => Product.fromJson(str);

Map<String, dynamic> productToJson(Product data) => (data.toJson());

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  int id = -1;

  @HiveField(1)
  String name = '';

  @HiveField(2)
  double retailPrice = 0.0;

  @HiveField(3)
  double mrp = 0.0;

  @HiveField(4)
  int qty = 0;

  @HiveField(5)
  int unitConversion = 1;

  @HiveField(6)
  int stock = 0;

  @HiveField(7)
  String dealer = '';

  @HiveField(8)
  String category = '';

  @HiveField(9)
  DateTime restocked = DateTime.now();

  @HiveField(10)
  bool includeVat = true;

  Product({
    required this.id,
    required this.qty,
    required this.unitConversion,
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
    unitConversion = json['unit_conversion'];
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
    product['unit_conversion'] = unitConversion.toString();
    product['retail'] = retailPrice.toString();
    product['mrp'] = mrp.toString();
    product['stock'] = stock.toString();
    product['dealer'] = dealer.toString();
    product['type'] = category.toString();
    product['VAT'] = includeVat.toString();

    return product;
  }
}
