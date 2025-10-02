import 'dart:convert';

Product getProductFromJson(Map<String, dynamic> str) => Product.fromJson(str);

String productToJson(Product data) => json.encode(data.toJson());

class Product {
  int id = -1, qty = 0, stock = 0;
  String name = '', dealer = '';
  double retailPrice = 0.0, mrp = 0.0;
  DateTime restocked = DateTime.now();

  Product({
    required this.id,
    required this.qty,
    required this.stock,
    required this.name,
    required this.dealer,
    required this.retailPrice,
    required this.mrp,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    qty = 0;
    stock = json['stock'];
    name = json['name'];
    dealer = json['dealer'] ?? '';
    retailPrice = double.parse(json['retail'].toString());
    mrp = double.parse(json['mrp'].toString());
  }

  Map<String, dynamic> toJson() {
    final product = <String, dynamic>{};

    product['id'] = id;
    product['stock'] = stock;
    product['name'] = name;
    product['dealer'] = dealer;
    product['retail'] = retailPrice;
    product['mrp'] = mrp;
    // product['restocked'] = restocked;

    return product;
  }
}
