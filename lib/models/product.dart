Product getProductFromJson(Map<String, dynamic> str) => Product.fromJson(str);

Map<String, dynamic> productToJson(Product data) => (data.toJson());

class Product {
  int id = -1, qty = 0, stock = 0;
  String name = '', dealer = '', category = '';
  double retailPrice = 0.0, mrp = 0.0;
  DateTime restocked = DateTime.now();

  Product({
    required this.id,
    required this.qty,
    required this.stock,
    required this.name,
    required this.dealer,
    required this.category,
    required this.retailPrice,
    required this.mrp,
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
  }

  Map<String, dynamic> toJson() {
    final product = <String, dynamic>{};

    // product['id'] = id;
    product['name'] = name.toString();
    product['retail'] = retailPrice.toString();
    product['mrp'] = mrp.toString();
    product['stock'] = stock.toString();
    product['dealer'] = dealer.toString();
    product['type'] = category.toString();

    return product;
  }
}
