import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/dependencies.dart';
import 'package:winery_shop/models/dealer.dart';
import 'package:winery_shop/models/expense.dart' as model_expenses;

class Expense extends GetxController {
  SB sb = SB.instance;
  Rx<TextEditingController> dealer = TextEditingController().obs,
      bill = TextEditingController().obs,
      cheque = TextEditingController().obs,
      rate = TextEditingController().obs,
      grossTotal = TextEditingController().obs,
      totalDiscount = TextEditingController(text: '0.0').obs,
      totalDiscountAmount = TextEditingController(text: '0.0').obs,
      roundOff = TextEditingController(text: '0.0').obs,
      vatAmount = TextEditingController(text: '0.0').obs,
      netTotal = TextEditingController().obs;
  RxList<Dealer> dealers = <Dealer>[].obs;
  RxBool loadingDealers = true.obs, processing = false.obs;
  Rx<model_expenses.Expense> expense = model_expenses.Expense(
    netTotal: 0.0.obs,
    grossTotal: 0.0.obs,
    discount: 0.0.obs,
    discountAmount: 0.0.obs,
    vat: 0.0.obs,
    roundOff: 0.0.obs,
    billNumber: ''.obs,
    dealer: ''.obs,
    items: <model_expenses.ExpenseProduct>[].obs,
    cheque: ''.obs,
  ).obs;

  Future<bool> postSummary() async {
    try {
      processing(true);
      // debugPrint(model_expenses.expenseToJson(expense.value).toString());
      await sb.supabase.client
          .from('order_summary')
          .insert(model_expenses.expenseToJson(expense.value))
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error placing order summary: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }

  calculateSummary() {
    grossTotal.value.clear();
    double temp = 0.0;

    for (var e in expense.value.items) {
      temp += e.total.value;
    }

    grossTotal.value.text = temp.toStringAsFixed(2);

    vatAmount.value.text = (temp * (13 / 100)).toStringAsFixed(2);
    double vatAddedTotal = temp + (temp * (13 / 100));

    totalDiscountAmount.value.text =
        (vatAddedTotal * ((double.parse(totalDiscount.value.text) / 100)))
            .toStringAsFixed(2);
    double discountedTotal =
        vatAddedTotal - double.parse(totalDiscountAmount.value.text);

    netTotal.value.text = discountedTotal.toStringAsFixed(2);
  }
}
