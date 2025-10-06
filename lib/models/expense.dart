import 'package:get/get.dart';

Expense getExpenseFromJson(Map<String, dynamic> str) => Expense.fromJson(str);

Map<String, dynamic> expenseToJson(Expense data) => data.toJson();

class Expense {
  RxDouble netTotal = 0.0.obs,
      grossTotal = 0.0.obs,
      discount = 0.0.obs,
      discountAmount = 0.0.obs,
      vat = 0.0.obs,
      roundOff = 0.0.obs;
  RxString billNumber = ''.obs, dealer = ''.obs, cheque = ''.obs;
  RxList<ExpenseProduct> items = <ExpenseProduct>[].obs;

  Expense({
    required this.netTotal,
    required this.grossTotal,
    required this.discount,
    required this.discountAmount,
    required this.vat,
    required this.roundOff,
    required this.billNumber,
    required this.cheque,
    required this.dealer,
    required this.items,
  });

  Expense.fromJson(Map<String, dynamic> json) {
    netTotal = json['net_total'];
    grossTotal = json['gross_total'];
    discount = json['discount'];
    discountAmount = json['discount_amount'];
    vat = json['vat'];
    roundOff = json['round_off'];
    billNumber = json['bill_number'];
    cheque = json['cheque_number'];
    dealer = json['dealer'];
    items.value = List<ExpenseProduct>.from(
      json['items'].map((model) => ExpenseProduct.fromJson(model)),
    );
  }

  Map<String, dynamic> toJson() {
    final expense = <String, dynamic>{};
    expense['items'] = {
      for (var v in items)
        {
          'name': (v.name.value.toString()),
          'qty': (v.qty.value.toString()),
          'rate': (v.rate.value.toString()),
          'discount': (v.discount.value.toString()),
          'total': (v.total.value.toString()),
        },
    }.toString().replaceAll('[', '{').replaceAll(']', '}');
    expense['cheque_number'] = cheque.value.toString();
    expense['net_total'] = netTotal.value.toString();
    expense['gross_total'] = grossTotal.value.toString();
    expense['discount'] = discount.value.toString();
    expense['discount_amount'] = discountAmount.value.toString();
    expense['vat'] = vat.value.toString();
    expense['round_off'] = roundOff.value.toString();
    expense['bill_number'] = billNumber.value.toString();
    expense['dealer'] = dealer.value.toString();
    return expense;
  }
}

ExpenseProduct getExpenseProductFromJson(Map<String, dynamic> str) =>
    ExpenseProduct.fromJson(str);

Map<String, dynamic> expenseProductToJson(ExpenseProduct data) => data.toJson();

class ExpenseProduct {
  RxString name = ''.obs;
  RxInt qty = 0.obs;
  RxDouble rate = 0.0.obs, discount = 0.0.obs, total = 0.0.obs;

  ExpenseProduct({
    required this.name,
    required this.qty,
    required this.rate,
    required this.discount,
    required this.total,
  });

  ExpenseProduct.fromJson(Map<String, dynamic> json) {
    name = json['name'].obs;
    qty = int.parse(json['qty'].toString()).obs;
    rate = double.parse(json['rate'].toString()).obs;
    discount = double.parse(json['discount'].toString()).obs;
    total = double.parse(json['total'].toString()).obs;
  }

  Map<String, dynamic> toJson() {
    final expense = <String, dynamic>{};
    expense['name'] = name.toString();
    expense['qty'] = qty.toString();
    expense['rate'] = rate.toString();
    expense['discount'] = discount.toString();
    expense['total'] = total.toString();
    return expense;
  }
}
