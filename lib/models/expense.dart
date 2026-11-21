import 'package:get/get.dart';

import '../misc/time_conversion.dart';

Expense getExpenseFromJson(Map<String, dynamic> str) => Expense.fromJson(str);

Map<String, dynamic> expenseToJson(Expense data) => data.toJson();

class Expense {
  double netTotal = 0.0,
      grossTotal = 0.0,
      discount = 0.0,
      discountAmount = 0.0,
      roundOff = 0.0;
  String billNumber = '', dealer = '';
  RxList<ExpenseProduct> items = <ExpenseProduct>[].obs;
  DateTime createdAt = DateTime.now();

  Expense({
    required this.netTotal,
    required this.grossTotal,
    required this.discount,
    required this.discountAmount,
    required this.roundOff,
    required this.billNumber,
    required this.dealer,
    required this.items,
    required this.createdAt,
  });

  Expense.fromJson(Map<String, dynamic> json) {
    netTotal = double.parse(json['net_total'].toString());
    grossTotal = double.parse(json['gross_total'].toString());
    discount = double.parse(json['discount'].toString());
    discountAmount = double.parse(json['discount_amount'].toString());
    roundOff = double.parse(json['round_off'].toString());
    billNumber = json['bill_number'].toString();
    dealer = json['dealer'].toString();
    items.value = extractExpenseItems(json['items']);
    createdAt = DateTime.parse(utcToNepaliString(json['created_at']));
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['items'] = {
      for (var v in items)
        {
          'name': (v.name.toString()),
          'qty': (v.qty.toString()),
          'rate': (v.rate.toString()),
          'discount': (v.discount.toString()),
          'total': (v.total.toString()),
        },
    }.toString().replaceAll('[', '{').replaceAll(']', '}');
    purchaseOrder['net_total'] = netTotal.toString();
    purchaseOrder['gross_total'] = grossTotal.toString();
    purchaseOrder['discount'] = discount.toString();
    purchaseOrder['discount_amount'] = discountAmount.toString();
    purchaseOrder['round_off'] = roundOff.toString();
    purchaseOrder['bill_number'] = billNumber.toString();
    purchaseOrder['dealer'] = dealer.toString();
    return purchaseOrder;
  }

  Map<String, dynamic> _parseExpenseItemList(List<dynamic> record) {
    final Map<String, dynamic> itemMap = {};
    for (final String field in record) {
      final parts = field.split(':');
      if (parts.length == 2) {
        final key = parts[0].trim();

        final valueString = parts[1].trim();

        switch (key) {
          case 'name':
            itemMap[key] = valueString;
            break;
          case 'qty':
            itemMap[key] = int.tryParse(valueString) ?? 0;
            break;
          case 'rate':
            itemMap[key] = double.tryParse(valueString) ?? 0.0;
            break;
          case 'discount':
            itemMap[key] = double.tryParse(valueString) ?? 0.0;
            break;
          case 'total':
            itemMap[key] = double.tryParse(valueString) ?? 0.0;
            break;
          default:
        }
      }
    }
    return itemMap;
  }

  List<ExpenseProduct> extractExpenseItems(List<dynamic> rawDataList) {
    return rawDataList.map((record) {
      final Map<String, dynamic> itemJson = _parseExpenseItemList(record);
      return ExpenseProduct.fromJson(itemJson);
    }).toList();
  }
}

ExpenseProduct getExpenseProductFromJson(Map<String, dynamic> str) =>
    ExpenseProduct.fromJson(str);

Map<String, dynamic> purchaseOrderProductToJson(ExpenseProduct data) =>
    data.toJson();

class ExpenseProduct {
  String name = '';
  double qty = 0.0, rate = 0.0, discount = 0.0, total = 0.0;

  ExpenseProduct({
    required this.name,
    required this.qty,
    required this.rate,
    required this.discount,
    required this.total,
  });

  ExpenseProduct.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    qty = double.parse(json['qty'].toString());
    rate = double.parse(json['rate'].toString());
    discount = double.parse(json['discount'].toString());
    total = double.parse(json['total'].toString());
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['name'] = name.toString();
    purchaseOrder['qty'] = qty.toString();
    purchaseOrder['rate'] = rate.toString();
    purchaseOrder['discount'] = discount.toString();
    purchaseOrder['total'] = total.toString();
    return purchaseOrder;
  }
}
