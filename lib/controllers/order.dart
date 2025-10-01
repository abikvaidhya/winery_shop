import 'package:get/get.dart';
import 'package:winery_shop/models/cart.dart';
import '../models/order.dart' as order_model;

class Order extends GetxController {
  order_model.Payment payment = order_model.Payment.cash;

  confirmOrder({required Cart cart}) {
    Map<String, int> products = {};
    for (var product in cart.products) {
      products[product.id.toString()] = product.qty;
    }
    order_model.Order order = order_model.Order(
      id: 0,
      products: products,
      total: cart.total.value,
      netTotal: cart.total.value,
      discountAmount: cart.discountAmount.value,
      discount: cart.discount.value,
      payment: payment,
    );
  }
}
