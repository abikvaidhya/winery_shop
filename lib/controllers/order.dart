import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/cart.dart';
import '../misc/dependencies.dart';
import '../models/order.dart' as order_model;

class Order extends GetxController {
  SB sb = SB.instance;
  RxBool processing = false.obs;

  Future<bool> confirmOrder({required Cart cart}) async {
    processing(true);
    try {
      Map<String, int> products = {};
      for (var product in cart.products) {
        products[product.name] = product.qty;
      }
      order_model.Order order = order_model.Order(
        id: 0,
        products: products,
        grossTotal: cart.grossTotal.value + (0.13 * cart.grossTotal.value),
        total: cart.total.value,
        discount: cart.discount.value,
        // discountAmount: cart.discountAmount.value,
        netTotal: cart.total.value - cart.discountAmount.value,
        remarks: 'cash',
        type: 'store',
        userId: sb.supabase.client.auth.currentUser!.id,
        createdAt: DateTime.now(),
      );

      await sb.supabase.client
          .from('orders')
          .insert(order_model.orderToJson(order))
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error placing order: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    updateStock(cart: cart);
    return true;
  }

  updateStock({required Cart cart}) async {
    debugPrint('>> updating stock quantity');
    for (var item in cart.products) {
      debugPrint(
        '>> updating for ${item.name}: ${item.stock} - ${item.qty} = ${item.stock - item.qty}',
      );
      await sb.supabase.client
          .from('products')
          .update({'stock': (item.stock - item.qty).toString()})
          .eq('id', item.id);
    }
  }
}
