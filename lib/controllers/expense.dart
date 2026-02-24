import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/constants.dart';
import '../misc/dependencies.dart';
import '../misc/time_conversion.dart';
import '../models/expense.dart' as model_expense;

class Expense extends GetxController {
  RxDouble netTotalSummary = 0.0.obs,
      grossTotalSummary = 0.0.obs,
      discTotalSummary = 0.0.obs;
  SB sb = SB.instance;
  Rx<TextEditingController> dealer = TextEditingController().obs,
      bill = TextEditingController().obs,
      grossTotal = TextEditingController().obs,
      totalDiscount = TextEditingController(text: '0.0').obs,
      totalDiscountAmount = TextEditingController(text: '0.0').obs,
      roundOff = TextEditingController(text: '0.0').obs,
      netTotal = TextEditingController().obs;
  RxBool loading = true.obs,
      processing = false.obs,
      dateSelected = false.obs,
      isFixed = false.obs;
  RxList<model_expense.Expense> expenseList = <model_expense.Expense>[].obs;
  model_expense.Expense expense = model_expense.Expense(
    netTotal: 0.0,
    grossTotal: 0.0,
    discount: 0.0,
    discountAmount: 0.0,
    roundOff: 0.0,
    billNumber: '',
    dealer: '',
    items: <model_expense.ExpenseProduct>[].obs,
    createdAt: DateTime.now(),
  );
  Rx<DateTimeRange> selectedDateRange = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month),
    end: DateTime.now(),
  ).obs;
  RxDouble netOut =
          0.0.obs, // total net amount
      totalQuantity = 0.0.obs; // sum of total quantity of each items sold
  RxInt totalItems = 0.obs; // total of all items, not their quantity

  // post expense summary
  Future<bool> postExpense() async {
    processing(true);
    debugPrint('>> preparing expense model');
    try {
      expense.billNumber = (bill.value.text);
      expense.dealer = (dealer.value.text);
      expense.grossTotal = (double.parse(grossTotal.value.text));
      expense.discount = (double.parse(totalDiscount.value.text));
      expense.discountAmount = (double.parse(totalDiscountAmount.value.text));
      expense.roundOff = (double.parse(roundOff.value.text));
      expense.netTotal = (double.parse(netTotal.value.text));

      await sb.supabase.client
          .from(expenses)
          .insert(model_expense.expenseToJson(expense))
          .catchError((e) => throw e);
      debugPrint('>> expense posted');
    } catch (e) {
      debugPrint('>> error posting expense: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }

  // calculate summary
  calculateSummary() {
    grossTotal.value.clear();
    double temp = 0.0;

    for (var e in expense.items) {
      temp += e.total;
    }

    grossTotal.value.text = temp.toStringAsFixed(2);

    totalDiscountAmount.value.text =
        (temp * ((double.parse(totalDiscount.value.text) / 100)))
            .toStringAsFixed(2);
    double discountedTotal =
        temp - double.parse(totalDiscountAmount.value.text);

    netTotal.value.text = discountedTotal.toStringAsFixed(2);
  }

  // expense summary
  Future<bool> fetchExpenseSummary({bool showAll = false}) async {
    loading(true);
    grossTotalSummary(0.0);
    discTotalSummary(0.0);
    netTotalSummary(0.0);

    try {
      if (showAll) {
        await sb.supabase.client
            .from(expenses)
            .select()
            .then((val) {
              expenseList(
                val.map((e) => model_expense.Expense.fromJson(e)).toList(),
              );
              generateReportSummary();
            })
            .catchError((e) => throw e);
      } else if (dateSelected.value) {
        await sb.supabase.client
            .from(expenses)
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
            .then((val) {
              expenseList(
                val.map((e) => model_expense.Expense.fromJson(e)).toList(),
              );
              generateReportSummary();
            })
            .catchError((e) => throw e);
      } else {
        await sb.supabase.client
            .from(expenses)
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.start.toString(),
              ).split('T')[0],
            )
            .then((val) {
              expenseList(
                val.map((e) => model_expense.Expense.fromJson(e)).toList(),
              );
              generateReportSummary();
            })
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error getting expense summary: ${e.toString()}');
    } finally {
      loading(false);
    }
    debugPrint('>> expense list: ${expenseList.length}');
    if (expenseList.isNotEmpty) {
      for (var e in expenseList) {
        grossTotalSummary.value += e.grossTotal;
        discTotalSummary.value += e.discountAmount;
        netTotalSummary.value += e.netTotal;
      }
    }
    return true;
  }

  // generate report summary
  generateReportSummary() {
    netOut(0.0);

    totalItems(0);
    totalQuantity(0);

    for (var o in expenseList) {
      netOut.value += o.netTotal;

      totalItems.value += o.items.length;

      for (var i in o.items) {
        totalQuantity.value += i.qty;
      }
    }

    debugPrint('>> Report Summary');
    debugPrint('>> total payments: ${expenseList.length}');
    // debugPrint('>> total items: ${totalItems.value}');
    // debugPrint('>> total quantity: ${totalQuantity.value}');
    debugPrint('>> net total: ${netOut.value}');
  }
}
