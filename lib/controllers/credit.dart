import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/constants.dart';
import '../misc/dependencies.dart';
import '../models/product.dart';
import '../models/sales_order.dart';
import '../controllers/inventory.dart' as controller_inventory;

class Credit extends GetxController {
  SB sb = SB.instance;
  Rx<SalesOrder> creditOrder = SalesOrder(
    id: -1,
    userId: -1,
    products: {},
    total: 0.0,
    discount: 0.0,
    netTotal: 0.0,
    grossTotal: 0.0,
    remarks: '',
    type: '',
    createdAt: DateTime.now(),
  ).obs;
  RxList<Product> products = <Product>[].obs;
  RxInt totalItem = 0.obs; // total items
  RxBool processing = false.obs;

  // fetch product from product table and maintain a temporary credit cart
  assignProducts({required SalesOrder creditOrder}) async {
    final inventory = Get.find<controller_inventory.Inventory>();

    this.creditOrder(creditOrder);

    // if (inventory.retrieveProductList().isEmpty) {
    //   await inventory.fetchAllProducts();
    // }

    for (var key in creditOrder.products.keys) {
      debugPrint('>> item: $key');
      var tempProduct = inventory.productBox.values.toList().firstWhere(
        (item) => item.name == key,
      );
      tempProduct.qty = creditOrder.products[key] ?? 1;
      products.add(tempProduct);
    }

    summarize();
  }

  // add selected product to the temporary credit cart
  addProduct({required Product product}) {
    products.add(product);

    creditOrder.value.products[product.name] = product.qty;

    summarize();
  }

  // remove product from credit cart
  removeProduct({required int index}) {
    creditOrder.value.products.remove(products[index].name);
    products.removeAt(index);

    summarize();
  }

  // calculate credit cart summary
  summarize() {
    double gross = 0.0, net = 0.0;
    totalItem(0);

    for (var e in products) {
      gross += (e.qty * e.retailPrice);
      net += (e.qty * e.mrp);
      totalItem += e.qty;
      creditOrder.value.products[e.name] = e.qty;
    }
    products.refresh(); // refresh credit cart items related UI

    creditOrder.value.grossTotal = gross;
    creditOrder.value.total = net;
    creditOrder.value.netTotal = net;

    creditOrder.refresh(); // refresh credit order variable related UI
  }

  Future<bool> updateCredit({bool clearCredit = false}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from(creditSalesOrders)
          .update(
            clearCredit
                ? {'paid': true}
                : {
                    'items': creditOrder.value.products.toString(),
                    'total': creditOrder.value.total,
                    'discount': creditOrder.value.discount,
                    'net_total': creditOrder.value.netTotal,
                    'gross_total': creditOrder.value.grossTotal,
                  },
          )
          .eq('id', creditOrder.value.id)
          .catchError((e) => throw e);
      debugPrint('>> updated successfully!');
    } catch (e) {
      debugPrint('>> error updating credit order: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }
}
