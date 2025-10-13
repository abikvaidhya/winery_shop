import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/constants.dart' as constants;

import '../misc/dependencies.dart';

class ProfitLossReport extends GetxController {
  SB sb = SB.instance;
  RxDouble netExpense = 0.0.obs, netPurchase = 0.0.obs, netSales = 0.0.obs;
  Rx<DateTimeRange> dateRange = DateTimeRange(
    start: DateTime.now().subtract(Duration(days: 1)),
    end: DateTime.now(),
  ).obs;

  createSummary() async {}


  // Future<bool> fetchPurchaseSummary() async {
  //   // loading(true);
  //   // grossTotalSummary(0.0);
  //   // discTotalSummary(0.0);
  //   // netTotalSummary(0.0);
  //   try {
  //     await sb.supabase.client
  //         .from(constants.purchaseOrders)
  //         .select()
  //         .gte('created_at', dateRange.value.start.toString())
  //         .lte(
  //       'created_at',
  //       dateRange.value.end.add(Duration(days: 1)).toString(),
  //     )
  //         .then((val) {
  //       // purchaseOrders(
  //       //   val
  //       //       .map((e) => model_purchase_order.PurchaseOrder.fromJson(e))
  //       //       .toList(),
  //       // );
  //       // createSummary();
  //     })
  //         .catchError((e) => throw e);
  //   } catch (e) {
  //     debugPrint('>> error getting purchase orders: ${e.toString()}');
  //   } finally {
  //     // loading(false);
  //   }
  //   // debugPrint('>> purchase order list: ${purchaseOrders.length}');
  //   if (purchaseOrders.isNotEmpty) {
  //     for (var e in purchaseOrders) {
  //       grossTotalSummary.value += e.grossTotal.value;
  //       // discTotalSummary.value += e.discountAmount.value;
  //       netTotalSummary.value += e.netTotal.value;
  //     }
  //   }
  //   return true;
  // }
}
