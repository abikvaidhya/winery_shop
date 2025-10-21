import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/time_conversion.dart';
import '../models/cart.dart';
import '../models/sales_order.dart';
import '../misc/dependencies.dart';
import '../misc/constants.dart' as constants;
import '../models/sales_order.dart' as sales_order_model;

class SalesOrder extends GetxController {
  SB sb = SB.instance;
  Rx<DateTimeRange?> selectedDateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  ).obs;
  RxBool loading = false.obs, processing = false.obs, dateSelected = false.obs;
  RxList<sales_order_model.SalesOrder> salesOrders = <sales_order_model.SalesOrder>[].obs;
  RxDouble grossSales =
          0.0.obs, // total gross amount
      netSales =
          0.0.obs, // total net amount
      netProfit = 0.0.obs; // total profit
  RxInt totalItems =
          0.obs, // total of all items, not their quantity
      totalQuantity = 0.obs; // sum of total quantity of each items sold

  Rx<TextEditingController> discountPerc = TextEditingController(
        text: '0.0',
      ).obs,
      remarksController = TextEditingController().obs,
      typeController = TextEditingController(text: 'store').obs;
  Rx<sales_order_model.Payment> payment = sales_order_model.Payment.cash.obs;
  Rx<sales_order_model.Type> type = sales_order_model.Type.store.obs;

  // get sales orders
  fetchSummary({bool isPods = false}) async {
    loading(true);
    salesOrders.clear();
    try {
      if (dateSelected.value) {
        await sb.supabase.client
            .from((isPods) ? constants.salesOrdersPods : constants.salesOrders)
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(selectedDateRange.value!.start.toString()),
            )
            .lte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value!.end.add(Duration(days: 1)).toString(),
              ),
            )
            .order('created_at', ascending: false)
            .then((val) {
              salesOrders(val.map((e) => sales_order_model.SalesOrder.fromJson(e)).toList());
            })
            .catchError((e) => throw e);
      } else {
        await sb.supabase.client
            .from((isPods) ? constants.salesOrdersPods : constants.salesOrders)
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value!.start.toString(),
              ).split('T')[0],
            )
            .order('created_at', ascending: false)
            .then((val) {
              salesOrders(val.map((e) => sales_order_model.SalesOrder.fromJson(e)).toList());
            })
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error getting sales orders: ${e.toString()}');
      rethrow;
    } finally {
      loading(false);
      if (salesOrders.isNotEmpty) createSummary();
    }
    return true;
  }

  // generate summary for order
  createSummary() {
    grossSales(0.0);
    netSales(0.0);

    netProfit(0.0);

    totalItems(0);
    totalQuantity(0);

    for (var o in salesOrders) {
      grossSales.value += o.grossTotal;
      netSales.value += o.netTotal;

      totalItems.value += o.products.keys.length;

      for (var i in o.products.keys) {
        totalQuantity.value += o.products[i] ?? 1;
      }
    }

    netProfit(netSales.value - grossSales.value);

    debugPrint('>> Sales Order Summary:');
    debugPrint('>> total orders: ${salesOrders.length}');
    debugPrint('>> total items: ${totalItems.value}');
    debugPrint('>> total quantity: ${totalQuantity.value}');
    debugPrint('>> gross total: ${grossSales.value}');
    debugPrint('>> net total: ${netSales.value}');
    debugPrint('>> profit: ${netProfit.value}');
  }

  // post sales order
  Future<bool> confirmOrder({required Cart cart}) async {
    processing(true);
    try {
      double grossPods = 0.0, netPods = 0.0, discountPods = 0.0; // pods summary

      Map<String, int> products = {}; // normal products
      Map<String, int> pods = {}; // pods

      for (var product in cart.products) {
        // normal products
        if (product.category.toLowerCase() != 'pods') {
          products[product.name] = product.qty;
        }
        // pods section
        else {
          pods[product.name] = product.qty;
          grossPods += product.qty * product.retailPrice;
          netPods += product.qty * product.mrp;
        }
      }

      discountPods =
          ((double.parse(discountPerc.value.text) / 100) *
          netPods); // pod discount value

      if (products.isNotEmpty) {
        sales_order_model.SalesOrder order = sales_order_model.SalesOrder(
          id: -1,
          products: products,
          grossTotal:
              (cart.grossTotal.value - grossPods) +
              (0.13 * (cart.grossTotal.value - grossPods)),
          total: cart.total.value - netPods,
          discount: cart.discount.value,
          // discount perc
          netTotal:
              (cart.total.value - netPods) -
              (cart.discountAmount.value - discountPods),
          remarks: (payment.value == Payment.mix)
              ? remarksController.value.text
              : payment.value.name,
          type: typeController.value.text,
          userId: sb.supabase.client.auth.currentUser!.id,
          createdAt: DateTime.now(),
        );

        // post normal order
        await sb.supabase.client
            .from(constants.salesOrders)
            .insert(sales_order_model.orderToJson(order))
            .catchError((e) => throw e);
      }

      if (pods.isNotEmpty) {
        sales_order_model.SalesOrder order = sales_order_model.SalesOrder(
          id: -1,
          products: pods,
          grossTotal: grossPods + (0.13 * grossPods),
          total: netPods,
          discount: cart.discount.value,
          // discount perc
          netTotal: netPods - discountPods,
          remarks: (payment.value == Payment.mix)
              ? remarksController.value.text
              : payment.value.name,
          type: typeController.value.text,
          userId: sb.supabase.client.auth.currentUser!.id,
          createdAt: DateTime.now(),
        );

        // post PODs order
        await sb.supabase.client
            .from(constants.salesOrdersPods)
            .insert(sales_order_model.orderToJson(order))
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error placing order: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    updateStock(cart: cart);
    return true;
  }

  // update each item stock in inventory
  updateStock({required Cart cart}) async {
    debugPrint('>> updating stock quantity');
    for (var item in cart.products) {
      debugPrint(
        '>> updating for ${item.name}: ${item.stock} - ${item.qty} = ${item.stock - item.qty}',
      );
      await sb.supabase.client
          .from(constants.products)
          .update({'stock': (item.stock - item.qty).toString()})
          .eq('id', item.id);
    }
  }
}
