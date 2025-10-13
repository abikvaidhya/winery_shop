import 'package:get/get.dart';

PurchaseOrder getPurchaseOrderFromJson(Map<String, dynamic> str) =>
    PurchaseOrder.fromJson(str);

Map<String, dynamic> purchaseOrderToJson(PurchaseOrder data) => data.toJson();

class PurchaseOrder {
  RxDouble netTotal = 0.0.obs,
      grossTotal = 0.0.obs,
      discount = 0.0.obs,
      discountAmount = 0.0.obs,
      vat = 0.0.obs,
      roundOff = 0.0.obs;
  RxString billNumber = ''.obs, dealer = ''.obs, cheque = ''.obs;
  RxList<PurchaseOrderProduct> items = <PurchaseOrderProduct>[].obs;

  PurchaseOrder({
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

  PurchaseOrder.fromJson(Map<String, dynamic> json) {
    netTotal = double.parse(json['net_total'].toString()).obs;
    grossTotal = double.parse(json['gross_total'].toString()).obs;
    discount = double.parse(json['discount'].toString()).obs;
    discountAmount = double.parse(json['discount_amount'].toString()).obs;
    vat = double.parse(json['vat'].toString()).obs;
    roundOff = double.parse(json['round_off'].toString()).obs;
    billNumber = (json['bill_number'].toString()).obs;
    cheque = (json['cheque_number'].toString()).obs;
    dealer = (json['dealer'].toString()).obs;
    items.value = extractPurchaseOrderItemItems(json['items']);
    // items.value = List<PurchaseOrderProduct>.from(
    //   json['items'].map((model) => PurchaseOrderProduct.fromJson(model)),
    // );
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['items'] = {
      for (var v in items)
        {
          'name': v.name.toString(),
          'qty': v.qty.toString(),
          'rate': v.rate.toString(),
          'discount': v.discount.toString(),
          'total': v.total.toString(),
        },
    }.toString().replaceAll('[', '{').replaceAll(']', '}');
    purchaseOrder['cheque_number'] = cheque.value.toString();
    purchaseOrder['net_total'] = netTotal.value.toString();
    purchaseOrder['gross_total'] = grossTotal.value.toString();
    purchaseOrder['discount'] = discount.value.toString();
    purchaseOrder['discount_amount'] = discountAmount.value.toString();
    purchaseOrder['vat'] = vat.value.toString();
    purchaseOrder['round_off'] = roundOff.value.toString();
    purchaseOrder['bill_number'] = billNumber.value.toString();
    purchaseOrder['dealer'] = dealer.value.toString();
    return purchaseOrder;
  }

  Map<String, dynamic> _parsePurchaseOrderItemList(List<dynamic> record) {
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
            itemMap[key] = (int.tryParse(valueString) ?? 0);
            break;
          case 'rate':
            itemMap[key] = (double.tryParse(valueString) ?? 0.0);
            break;
          case 'discount':
            itemMap[key] = (double.tryParse(valueString) ?? 0.0);
            break;
          case 'total':
            itemMap[key] = (double.tryParse(valueString) ?? 0.0);
            break;
          default:
        }
      }
    }
    return itemMap;
  }

  List<PurchaseOrderProduct> extractPurchaseOrderItemItems(
    List<dynamic> rawDataList,
  ) {
    return rawDataList.map((record) {
      final Map<String, dynamic> itemJson = _parsePurchaseOrderItemList(record);
      return PurchaseOrderProduct.fromJson(itemJson);
    }).toList();
  }
}

PurchaseOrderProduct getPurchaseOrderProductFromJson(
  Map<String, dynamic> str,
) => PurchaseOrderProduct.fromJson(str);

Map<String, dynamic> purchaseOrderProductToJson(PurchaseOrderProduct data) =>
    data.toJson();

class PurchaseOrderProduct {
  RxString name = ''.obs;
  RxInt qty = 0.obs, stock = 0.obs;
  RxDouble rate = 0.0.obs, discount = 0.0.obs, total = 0.0.obs;

  PurchaseOrderProduct({
    required this.name,
    required this.qty,
    required this.stock,
    required this.rate,
    required this.discount,
    required this.total,
  });

  PurchaseOrderProduct.fromJson(Map<String, dynamic> json) {
    name = json['name'].toString().obs;
    qty = int.parse(json['qty'].toString()).obs;
    stock = 0.obs;
    rate = double.parse(json['rate'].toString()).obs;
    discount = double.parse(json['discount'].toString()).obs;
    total = double.parse(json['total'].toString()).obs;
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
