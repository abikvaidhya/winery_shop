import 'package:get/get.dart';

Expense getExpenseFromJson(Map<String, dynamic> str) => Expense.fromJson(str);

Map<String, dynamic> expenseToJson(Expense data) => data.toJson();

class Expense {
  RxDouble netTotal = 0.0.obs,
      grossTotal = 0.0.obs,
      discount = 0.0.obs,
      discountAmount = 0.0.obs,
      roundOff = 0.0.obs;
  RxString billNumber = ''.obs, dealer = ''.obs;
  RxList<ExpenseProduct> items = <ExpenseProduct>[].obs;

  Expense({
    required this.netTotal,
    required this.grossTotal,
    required this.discount,
    required this.discountAmount,
    required this.roundOff,
    required this.billNumber,
    required this.dealer,
    required this.items,
  });

  Expense.fromJson(Map<String, dynamic> json) {
    netTotal = double.parse(json['net_total'].toString()).obs;
    grossTotal = double.parse(json['gross_total'].toString()).obs;
    discount = double.parse(json['discount'].toString()).obs;
    discountAmount = double.parse(json['discount_amount'].toString()).obs;
    roundOff = double.parse(json['round_off'].toString()).obs;
    billNumber = json['bill_number'].toString().obs;
    dealer = json['dealer'].toString().obs;
    items.value = extractExpenseItems(json['items']);
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['items'] = {
      for (var v in items)
        {
          'name': (v.name.value.toString()),
          'qty': (v.qty.value.toString()),
          'rate': (v.rate.value.toString()),
          'discount': (v.discount.value.toString()),
          'total': (v.total.value.toString()),
        },
    }.toString().replaceAll('[', '{').replaceAll(']', '}');
    purchaseOrder['net_total'] = netTotal.value.toString();
    purchaseOrder['gross_total'] = grossTotal.value.toString();
    purchaseOrder['discount'] = discount.value.toString();
    purchaseOrder['discount_amount'] = discountAmount.value.toString();
    purchaseOrder['round_off'] = roundOff.value.toString();
    purchaseOrder['bill_number'] = billNumber.value.toString();
    purchaseOrder['dealer'] = dealer.value.toString();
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
  RxString name = ''.obs;
  RxDouble qty = 0.0.obs;
  RxDouble rate = 0.0.obs, discount = 0.0.obs, total = 0.0.obs;

  ExpenseProduct({
    required this.name,
    required this.qty,
    required this.rate,
    required this.discount,
    required this.total,
  });

  ExpenseProduct.fromJson(Map<String, dynamic> json) {
    name.value = json['name'];
    qty.value = double.parse(json['qty'].toString());
    rate.value = double.parse(json['rate'].toString());
    discount.value = double.parse(json['discount'].toString());
    total.value = double.parse(json['total'].toString());
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['name'] = name.obs.toString();
    purchaseOrder['qty'] = qty.obs.toString();
    purchaseOrder['rate'] = rate.obs.toString();
    purchaseOrder['discount'] = discount.obs.toString();
    purchaseOrder['total'] = total.obs.toString();
    return purchaseOrder;
  }
}
