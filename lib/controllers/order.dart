import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/models/cart.dart';
import 'package:winery_shop/screens/components/snackbar.dart';
import '../misc/dependencies.dart';
import '../models/order.dart' as order_model;

class Order extends GetxController {
  SB sb = SB.instance;
  RxBool processing = false.obs;

  Future<bool> confirmOrder({required Cart cart}) async {
    Map<String, int> products = {};
    for (var product in cart.products) {
      products[product.name] = product.qty;
    }
    order_model.Order order = order_model.Order(
      id: 0,
      products: products,
      grossTotal: cart.grossTotal.value,
      total: cart.total.value,
      discount: cart.discount.value,
      discountAmount: cart.discountAmount.value,
      netTotal: cart.total.value - cart.discountAmount.value,
      remarks: 'fonepay',
      type: 'store',
      userId: sb.supabase.client.auth.currentUser!.id,
    );

    try {
      processing(true);
      debugPrint(order_model.orderToJson(order).toString());
      await sb.supabase.client
          .from('orders')
          .insert(order_model.orderToJson(order))
          .then((s) {
            Future.delayed(const Duration(seconds: 1), () {
              return true;
            });
            debugPrint('>> order success');
            updateStock(cart: cart);
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error placing order: ${e.toString()}');
      DisplaySnackBar().show(title: 'Error', message: e.toString());
    } finally {
      processing(false);
    }
    return false;
  }

  updateStock({required Cart cart}) async {
    debugPrint('>> updating stock price');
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
