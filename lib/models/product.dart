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
  String unit = 'ml';

  @HiveField(11)
  double unitAmount = 0.0;

  @HiveField(12)
  String barcode = '';

  @HiveField(13)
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
    required this.barcode,
    required this.unit,
    required this.unitAmount,
    required this.includeVat,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    qty = 0;
    unitConversion = json['bulk_qty'];
    stock = json['stock'];
    name = json['name'];
    dealer = json['dealer'] ?? '';
    category = json['type'] ?? '';
    retailPrice = double.parse(json['retail'].toString());
    mrp = double.parse(json['mrp'].toString());
    barcode = (json['barcode'].toString());
    unit = (json['unit'].toString());
    unitAmount = double.parse(json['amount'].toString());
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
    product['bulk_qty'] = unitConversion.toString();
    product['unit'] = unit.toString();
    product['amount'] = unitAmount.toString();
    product['barcode'] = barcode.toString();

    return product;
  }
}
