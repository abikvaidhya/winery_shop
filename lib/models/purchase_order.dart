import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/time_conversion.dart';

PurchaseOrder getPurchaseOrderFromJson(Map<String, dynamic> str) =>
    PurchaseOrder.fromJson(str);

Map<String, dynamic> purchaseOrderToJson(PurchaseOrder data) =>
    data.toJson(); // normal purchase order

Map<String, dynamic> snacksPurchaseOrderToJson(PurchaseOrder data) =>
    data.toSnacksJson(); // snacks purchase order

Map<String, dynamic> podPurchaseOrderToJson(PurchaseOrder data) =>
    data.toPODsJson(); // purchase order for pods

Map<String, dynamic> purchaseOrderReturnToJson(PurchaseOrder data) =>
    data.toJsonReturn();

class PurchaseOrder {
  double netTotal = 0.0,
      grossTotal = 0.0,
      discount = 0.0,
      discountAmount = 0.0,
      vat = 0.0,
      roundOff = 0.0;
  DateTime createdAt = DateTime.now(), paymentDate = DateTime.now();
  String billNumber = '', dealer = '', cheque = '';
  List<PurchaseOrderProduct> items = <PurchaseOrderProduct>[];
  bool paid = false, chequed = false;

  PurchaseOrder({
    required this.netTotal,
    required this.grossTotal,
    required this.discount,
    required this.discountAmount,
    required this.vat,
    required this.createdAt,
    required this.roundOff,
    required this.billNumber,
    required this.cheque,
    required this.dealer,
    required this.items,
    required this.paid,
    required this.chequed,
    required this.paymentDate,
  });

  PurchaseOrder.fromJson(Map<String, dynamic> json) {
    netTotal = double.parse((json['net_total']).toString());
    grossTotal = double.parse((json['gross_total']).toString());
    discount = double.parse((json['discount']).toString());
    discountAmount = double.parse((json['discount_amount']).toString());
    vat = double.parse((json['vat']).toString());
    roundOff = double.parse((json['round_off']).toString());
    billNumber = ((json['bill_number']).toString());
    cheque = ((json['cheque_number'] ?? '--').toString());
    dealer = ((json['dealer']).toString());
    items = extractPurchaseOrderItemItems(json['items']);
    createdAt = DateTime.parse(utcToNepaliString(json['created_at']));
    paymentDate = DateTime.parse(utcToNepaliString(json['payment_date']));
    paid = bool.parse((json['paid'] ?? false).toString());
    chequed = bool.parse((json['chequed'] ?? false).toString());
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
    purchaseOrder['cheque_number'] = cheque.toString();
    purchaseOrder['net_total'] = netTotal.toString();
    purchaseOrder['gross_total'] = grossTotal.toString();
    purchaseOrder['discount'] = discount.toString();
    purchaseOrder['discount_amount'] = discountAmount.toString();
    purchaseOrder['vat'] = vat.toString();
    purchaseOrder['round_off'] = roundOff.toString();
    purchaseOrder['bill_number'] = billNumber.toString();
    purchaseOrder['dealer'] = dealer.toString();
    purchaseOrder['payment_date'] = DateTime.now()
        .add(Duration(days: 21))
        .toString();
    purchaseOrder['chequed'] = chequed;
    purchaseOrder['paid'] = paid;
    return purchaseOrder;
  }

  Map<String, dynamic> toSnacksJson() {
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
    purchaseOrder['cheque_number'] = cheque.toString();
    purchaseOrder['net_total'] = netTotal.toString();
    purchaseOrder['gross_total'] = grossTotal.toString();
    purchaseOrder['discount'] = discount.toString();
    purchaseOrder['discount_amount'] = discountAmount.toString();
    purchaseOrder['vat'] = vat.toString();
    purchaseOrder['round_off'] = roundOff.toString();
    purchaseOrder['bill_number'] = billNumber.toString();
    purchaseOrder['dealer'] = dealer.toString();
    purchaseOrder['payment_date'] = DateTime.now()
        .add(Duration(days: 21))
        .toString();
    // purchaseOrder['chequed'] = chequed;
    // purchaseOrder['paid'] = paid;
    return purchaseOrder;
  }

  Map<String, dynamic> toPODsJson() {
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
    purchaseOrder['net_total'] = netTotal.toString();
    purchaseOrder['gross_total'] = grossTotal.toString();
    purchaseOrder['discount'] = discount.toString();
    purchaseOrder['discount_amount'] = discountAmount.toString();
    purchaseOrder['vat'] = vat.toString();
    purchaseOrder['bill_number'] = billNumber.toString();
    purchaseOrder['dealer'] = dealer.toString();
    purchaseOrder['paid'] = paid;
    // purchaseOrder['cheque_number'] = cheque.toString();
    // purchaseOrder['round_off'] = roundOff.toString();
    // purchaseOrder['payment_date'] = DateTime.now()
    //     .add(Duration(days: 21))
    //     .toString();
    // purchaseOrder['chequed'] = chequed;

    return purchaseOrder;
  }

  Map<String, dynamic> toJsonReturn() {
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
    purchaseOrder['net_total'] = netTotal.toString();
    purchaseOrder['gross_total'] = grossTotal.toString();
    purchaseOrder['bill_number'] = billNumber.toString();
    purchaseOrder['dealer'] = dealer.toString();
    return purchaseOrder;
  }

  Map<String, dynamic> _parsePurchaseOrderItemList(List<dynamic> record) {
    final Map<String, dynamic> itemMap = {};
    // debugPrint('>> purchase item record: ${record.toString()}');

    for (final String field in record) {
      final parts = field.split(':');
      if (parts.length == 2) {
        final key = parts[0].trim();

        final valueString = parts[1].trim();

        // debugPrint('>> field: $key');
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
            // debugPrint('>> field: $key ${double.tryParse(valueString)}');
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
  RxInt qty = 0.obs, bulk = 0.obs, stock = 0.obs, id = (-1).obs;
  RxDouble rate = 0.0.obs, discount = 0.0.obs, total = 0.0.obs;

  PurchaseOrderProduct({
    required this.id,
    required this.name,
    required this.qty,
    required this.stock,
    required this.rate,
    required this.bulk,
    required this.discount,
    required this.total,
  });

  PurchaseOrderProduct.fromJson(Map<String, dynamic> json) {
    // debugPrint('>> total: ${double.parse(json['total'].toString())}');
    id = (-1).obs;
    name = json['name'].toString().obs;
    qty = int.parse(json['qty'].toString()).obs;
    stock = 0.obs;
    rate = double.parse(json['rate'].toString()).obs;
    bulk = int.parse((json['conversion'] ?? '0').toString()).obs;
    discount = double.parse(json['discount'].toString()).obs;
    total = double.parse(json['total'].toString()).obs;
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['name'] = name.toString();
    purchaseOrder['qty'] = qty.toString();
    purchaseOrder['rate'] = rate.toString();
    purchaseOrder['conversion'] = bulk.toString();
    purchaseOrder['discount'] = discount.toString();
    purchaseOrder['total'] = total.toString();
    return purchaseOrder;
  }
}
