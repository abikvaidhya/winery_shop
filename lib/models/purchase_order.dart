import 'package:get/get.dart';
import '../models/product.dart';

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
  RxList<Product> items = <Product>[].obs;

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
    netTotal = json['net_total'];
    grossTotal = json['gross_total'];
    discount = json['discount'];
    discountAmount = json['discount_amount'];
    vat = json['vat'];
    roundOff = json['round_off'];
    billNumber = json['bill_number'];
    cheque = json['cheque_number'];
    dealer = json['dealer'];
    items.value = List<Product>.from(
      json['items'].map((model) => Product.fromJson(model)),
    );
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['items'] = {
      for (var v in items)
        {
          'name': v.name.toString(),
          'retail': v.retailPrice.toString(),
          'mrp': v.mrp.toString(),
          'stock': v.stock.toString(),
          'dealer': v.dealer.toString(),
          'type': v.category.toString(),

          // 'name': (v.name.value.toString()),
          // 'qty': (v.qty.value.toString()),
          // 'rate': (v.rate.value.toString()),
          // 'discount': (v.discount.value.toString()),
          // 'total': (v.total.value.toString()),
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
}

PurchaseOrderProduct getPurchaseOrderProductFromJson(
  Map<String, dynamic> str,
) => PurchaseOrderProduct.fromJson(str);

Map<String, dynamic> purchaseOrderProductToJson(PurchaseOrderProduct data) =>
    data.toJson();

class PurchaseOrderProduct {
  RxString name = ''.obs;
  RxInt qty = 0.obs;
  RxDouble rate = 0.0.obs, discount = 0.0.obs, total = 0.0.obs;

  PurchaseOrderProduct({
    required this.name,
    required this.qty,
    required this.rate,
    required this.discount,
    required this.total,
  });

  PurchaseOrderProduct.fromJson(Map<String, dynamic> json) {
    name = json['name'].obs;
    qty = int.parse(json['qty'].toString()).obs;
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
