import 'package:get/get.dart';
import '../models/product.dart';

Cart getCartFromJson(Map<String, dynamic> str) => Cart.fromJson(str);

Map<String, dynamic> cartToJson(Cart data) => data.toJson();

class Cart {
  RxList<Product> products = <Product>[].obs;
  RxDouble grossTotal = 0.0.obs,
      total = 0.0.obs,
      netTotal = 0.0.obs,
      discount = 0.0.obs,
      discountAmount = 0.0.obs,
      vatAmount = 0.0.obs;

  Cart({
    required this.products,
    required this.grossTotal,
    required this.total,
    required this.netTotal,
    required this.discount,
    required this.discountAmount,
    required this.vatAmount,
  });

  Cart.fromJson(Map<String, dynamic> json) {
    products(json['products']);
    grossTotal(json['grossTotal']);
    total(json['total']);
    netTotal(json['netTotal']);
    discount(json['discount']);
    discountAmount(json['discountAmount']);
    vatAmount(json['vatAmount']);
  }

  Map<String, dynamic> toJson() {
    final cart = <String, dynamic>{};
    cart['products'] = products;
    cart['grossTotal'] = grossTotal.value;
    cart['total'] = total.value;
    cart['netTotal'] = netTotal.value;
    cart['discount'] = discount.value;
    cart['discountAmount'] = discountAmount.value;
    cart['vatAmount'] = vatAmount.value;
    return cart;
  }
}
