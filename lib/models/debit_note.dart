import 'package:get/get.dart';
import 'package:winery_shop/models/purchase_order.dart';

DebitNote getDebitNoteFromJson(Map<String, dynamic> str) =>
    DebitNote.fromJson(str);

Map<String, dynamic> debitNoteToJson(DebitNote data) => data.toJson();

class DebitNote {
  RxString dealer = ''.obs, address = ''.obs, pan = ''.obs, bill = ''.obs;
  Rx<DateTime> date = DateTime.now().obs;
  RxList<PurchaseOrderProduct> items = <PurchaseOrderProduct>[].obs;

  DebitNote({
    required this.dealer,
    required this.address,
    required this.pan,
    required this.bill,
    required this.date,
    required this.items,
  });

  DebitNote.fromJson(Map<String, dynamic> json) {
    dealer = json['dealer'];
    address = json['address'];
    pan = json['pan'];
    bill = json['bill'];
    date = json['date'];
    dealer = json['dealer'];
    items.value = List<PurchaseOrderProduct>.from(
      json['items'].map((model) => PurchaseOrderProduct.fromJson(model)),
    );
  }

  Map<String, dynamic> toJson() {
    final purchaseOrder = <String, dynamic>{};
    purchaseOrder['items'] = {
      for (var v in items)
        {
          'name': v.name.toString(),
          'qty': v.qty.toString(),
          'rate': v.rate.toString(),
          'amount': v.total.toString(),
        },
    }.toString().replaceAll('[', '{').replaceAll(']', '}');
    purchaseOrder['dealer'] = dealer.value.toString();
    purchaseOrder['address'] = address.value.toString();
    purchaseOrder['pan'] = pan.value.toString();
    purchaseOrder['bill'] = bill.value.toString();
    purchaseOrder['date'] = date.value.toString();
    purchaseOrder['dealer'] = dealer.value.toString();
    return purchaseOrder;
  }
}
