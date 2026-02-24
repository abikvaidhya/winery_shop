import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/constants.dart' as constants;
import '../misc/dependencies.dart';
import '../misc/time_conversion.dart';
import '../models/expense.dart';
import '../models/sales_order.dart';
import '../models/purchase_order.dart';

class ProfitLoss extends GetxController {
  SB sb = SB.instance;
  RxBool loadingPurchase = false.obs,
      loadingSales = false.obs,
      loadingExpenses = false.obs,
      dateSelected = false.obs;
  RxDouble netExpense = 0.0.obs,
      netPurchase = 0.0.obs,
      netSales = 0.0.obs,
      grossExpense = 0.0.obs,
      grossPurchase = 0.0.obs,
      grossSales = 0.0.obs,
      netProfit = 0.0.obs;
  Rx<DateTimeRange> selectedDateRange = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month),
    end: DateTime.now(),
  ).obs;
  RxList<PurchaseOrder> purchaseOrders = <PurchaseOrder>[].obs;
  RxList<SalesOrder> salesOrders = <SalesOrder>[].obs;
  RxList<Expense> expenses = <Expense>[].obs;

  createSummary({bool isPods = false, bool showAll = false}) async {
    debugPrint('>> pod summary: $isPods');

    await fetchPurchaseSummary(isPods: isPods, showAll: showAll);
    await fetchSalesSummary(isPods: isPods, showAll: showAll);
    if (!isPods) await fetchExpenseSummary(showAll: showAll);

    netProfit(0.0);

    netProfit(netSales.value - (grossSales.value + netExpense.value));
    debugPrint('>> net sales: ${netSales.value}');
    debugPrint('>> net purchase: ${netPurchase.value}');
    debugPrint('>> net expense: ${netExpense.value}');
    debugPrint('>> net profit: ${netProfit.value}');
  }

  fetchPurchaseSummary({bool isPods = false, bool showAll = false}) async {
    loadingPurchase(true);
    netPurchase(0.0);
    grossPurchase(0.0);
    purchaseOrders.clear();

    // debugPrint('>> fetching purchase order: $isPods');
    try {
      // show all
      if (showAll) {
        await sb.supabase.client
            .from(
              (isPods)
                  ? constants.purchaseOrdersPods
                  : constants.purchaseOrders,
            )
            .select()
            .order('created_at', ascending: false)
            .then((val) {
              purchaseOrders(
                val.map((e) => PurchaseOrder.fromJson(e)).toList(),
              );
            })
            .catchError((e) => throw e);
      }
      // selected date data
      else if (dateSelected.value) {
        await sb.supabase.client
            .from(
              (isPods)
                  ? constants.purchaseOrdersPods
                  : constants.purchaseOrders,
            )
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(selectedDateRange.value.start.toString()),
            )
            .lte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.end.add(Duration(days: 1)).toString(),
              ),
            )
            .order('created_at', ascending: false)
            .then((val) {
              purchaseOrders(
                val.map((e) => PurchaseOrder.fromJson(e)).toList(),
              );
            })
            .catchError((e) => throw e);
      }
      // initial data
      else {
        await sb.supabase.client
            .from(
              (isPods)
                  ? constants.purchaseOrdersPods
                  : constants.purchaseOrders,
            )
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.start.toString(),
              ).split('T')[0],
            )
            .order('created_at', ascending: false)
            .then((val) {
              purchaseOrders(
                val.map((e) => PurchaseOrder.fromJson(e)).toList(),
              );
            })
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error getting purchase orders: ${e.toString()}');
    } finally {
      loadingPurchase(false);
    }
    debugPrint('>> purchase order list: ${purchaseOrders.length}');
    if (purchaseOrders.isNotEmpty) {
      for (var e in purchaseOrders) {
        grossPurchase.value += e.grossTotal;
        netPurchase.value += e.netTotal;
      }
    }
    // return true;
  }

  fetchSalesSummary({bool isPods = false, bool showAll = false}) async {
    loadingSales(true);
    netSales(0.0);
    grossSales(0.0);
    salesOrders.clear();

    debugPrint('>> fetching sales order: $isPods');
    try {
      if (showAll) {
        await sb.supabase.client
            .from((isPods) ? constants.salesOrdersPods : constants.salesOrders)
            .select()
            .then((val) {
              salesOrders(val.map((e) => SalesOrder.fromJson(e)).toList());
            })
            .catchError((e) => throw e);
      } else if (dateSelected.value) {
        await sb.supabase.client
            .from((isPods) ? constants.salesOrdersPods : constants.salesOrders)
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(selectedDateRange.value.start.toString()),
            )
            .lte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.end.add(Duration(days: 1)).toString(),
              ),
            )
            .order('created_at', ascending: false)
            .then((val) {
              salesOrders(val.map((e) => SalesOrder.fromJson(e)).toList());
            })
            .catchError((e) => throw e);
      } else {
        await sb.supabase.client
            .from((isPods) ? constants.salesOrdersPods : constants.salesOrders)
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.start.toString(),
              ).split('T')[0],
            )
            .order('created_at', ascending: false)
            .then((val) {
              salesOrders(val.map((e) => SalesOrder.fromJson(e)).toList());
            })
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error getting sales orders: ${e.toString()}');
      rethrow;
    } finally {
      loadingSales(false);
    }
    debugPrint('>> sales order list: ${salesOrders.length}');

    if (salesOrders.isNotEmpty) {
      for (var e in salesOrders) {
        grossSales.value += e.grossTotal;
        netSales.value += e.netTotal;
      }
    }
    // return true;
  }

  fetchExpenseSummary({bool showAll = false}) async {
    loadingExpenses(true);

    grossExpense(0.0);
    netExpense(0.0);

    expenses.clear();

    debugPrint('>> fetching expense order: false');

    try {
      if (showAll) {
        await sb.supabase.client
            .from(constants.expenses)
            .select()
            .then((val) {
              expenses(val.map((e) => Expense.fromJson(e)).toList());
            })
            .catchError((e) => throw e);
      } else if (dateSelected.value) {
        await sb.supabase.client
            .from(constants.expenses)
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.start.toIso8601String(),
              ),
            )
            .lte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.end
                    .add(Duration(days: 1))
                    .toIso8601String(),
              ),
            )
            .order('created_at', ascending: false)
            .then((val) {
              expenses(val.map((e) => Expense.fromJson(e)).toList());
              // createSummary();
            })
            .catchError((e) => throw e);
      } else {
        await sb.supabase.client
            .from(constants.expenses)
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.start.toString(),
              ).split('T')[0],
            )
            .order('created_at', ascending: false)
            .then((val) {
              expenses(val.map((e) => Expense.fromJson(e)).toList());
              // createSummary();
            })
            .catchError((e) => throw e);
      }
      // if (dateSelected.value) {
      //   await sb.supabase.client
      //       .from(constants.expenses)
      //       .select()
      //       .gte(
      //         'created_at',
      //         nepaliToUtcString(selectedDateRange.value.start.toString()),
      //       )
      //       .lte(
      //         'created_at',
      //         nepaliToUtcString(
      //           selectedDateRange.value.end.add(Duration(days: 1)).toString(),
      //         ),
      //       )
      //       .then((val) {
      //         expenses(val.map((e) => Expense.fromJson(e)).toList());
      //       })
      //       .catchError((e) => throw e);
      // }
      // else {
      //   await sb.supabase.client
      //       .from(constants.expenses)
      //       .select()
      //       .gte(
      //         'created_at',
      //         nepaliToUtcString(
      //           selectedDateRange.value.start.toString(),
      //         ).split('T')[0],
      //       )
      //       .then((val) {
      //         expenses(val.map((e) => Expense.fromJson(e)).toList());
      //       })
      //       .catchError((e) => throw e);
      // }
    } catch (e) {
      debugPrint('>> error getting expense summary: ${e.toString()}');
    } finally {
      loadingExpenses(false);
    }
    debugPrint('>> expense list: ${expenses.length}');
    if (expenses.isNotEmpty) {
      for (var e in expenses) {
        grossExpense.value += e.grossTotal;
        netExpense.value += e.netTotal;
      }
    }
    // return true;
  }
}
