import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/cart.dart' as cart_model;
import '../models/product.dart';
import '../screens/home.dart';

class Cart extends GetxController {
  Rx<TextEditingController> customerAmount =
      TextEditingController().obs; // customer provided cash amount
  RxInt returnAmount = 0.obs; // return amount for cash
  Rx<cart_model.Cart> cart = cart_model.Cart(
    products: <Product>[].obs,
    total: 0.0.obs,
    grossTotal: 0.0.obs,
    netTotal: 0.0.obs,
    discount: 0.0.obs,
    discountAmount: 0.0.obs,
    vatAmount: 0.0.obs,
  ).obs;

  removeItem({required Product product}) {
    cart.value.products.remove(product);
    updateTotal();
  }

  updateCart({required Product product, bool add = true}) {
    try {
      if (add) {
        bool exists = false;
        for (var e in cart.value.products) {
          if (product.id == e.id) {
            exists = true;
            e.qty++;
            break;
          }
        }
        if (!exists) {
          product.qty = 1;
          cart.value.products.add(product);
        }
      } else {
        for (var e in cart.value.products) {
          if (product.id == e.id) {
            e.qty--;
            if (e.qty < 1) cart.value.products.remove(e);
            break;
          }
        }
      }
      debugPrint('>> cart item qty: ${cart.value.products.length}');
    } catch (e) {
      debugPrint('>> error adding to cart: ${e.toString()}');
    } finally {
      updateTotal();
    }
  }

  updateTotal() {
    cart.value.total(0);
    cart.value.netTotal(0);
    cart.value.grossTotal(0);

    for (var product in cart.value.products) {
      cart.value.total(cart.value.total.value + (product.mrp * product.qty));
      cart.value.grossTotal(
        cart.value.grossTotal.value + (product.retailPrice * product.qty),
      );
    }

    cart.value.discountAmount(
      (cart.value.discount / 100) * cart.value.total.value,
    );

    cart.value.netTotal(
      cart.value.total.value - cart.value.discountAmount.value,
    );

    cart.value.products.refresh();
  }

  // check if discount % is viable or not
  bool checkDiscountPolicy({required double perc}) {
    bool hasPod = false;
    // check if cart has POD
    for (var product in cart.value.products) {
      if (product.category.toLowerCase() == 'pods') {
        hasPod = true;
      }
    }
    if (hasPod) {
      return perc <= 2;
    } else if (cart.value.total >= 10000) {
      return perc <= 2.5;
    } else {
      return perc <= 1.5;
    }
  }

  clearCart({bool home = false}) {
    cart = cart_model.Cart(
      products: <Product>[].obs,
      total: 0.0.obs,
      grossTotal: 0.0.obs,
      netTotal: 0.0.obs,
      discount: 0.0.obs,
      discountAmount: 0.0.obs,
      vatAmount: 0.0.obs,
    ).obs;

    returnAmount(0); // reset return amount
    customerAmount.value.text = '0'; // reset customer amount

    if (home) {
      cart.refresh();
    } else {
      Get.offAll(() => Home());
    }
  }
}
