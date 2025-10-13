import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/order.dart';
import '../misc/dependencies.dart';
import '../misc/constants.dart' as constants;

class SalesOrder extends GetxController {
  SB sb = SB.instance;
  Rx<DateTimeRange?> selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(Duration(days: 1)),
    end: DateTime.now(),
  ).obs;
  RxBool loading = true.obs, processing = true.obs, dateSelected = false.obs;
  RxList<Order> salesOrders = <Order>[].obs;
  RxDouble grossSales =
          0.0.obs, // total gross amount
      netSales =
          0.0.obs, // total net amount
      netProfit = 0.0.obs; // total profit
  RxInt totalItems =
          0.obs, // total of all items, not their quantity
      totalQuantity = 0.obs; // sum of total quantity of each items sold

  fetchSummary() async {
    loading(true);
    salesOrders.clear();
    try {
      await sb.supabase.client
          .from(constants.salesOrders)
          .select()
          .gte('created_at', selectedDateRange.value!.start.toString())
          .lte(
            'created_at',
            selectedDateRange.value!.end.add(Duration(days: 1)).toString(),
          )
          .order('created_at', ascending: false)
          .then((val) {
            salesOrders(val.map((e) => Order.fromJson(e)).toList());
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error getting sales orders: ${e.toString()}');
      rethrow;
    } finally {
      loading(false);
      if (salesOrders.isNotEmpty) createSummary();
    }
    return true;
  }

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
}
