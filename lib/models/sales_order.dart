import 'package:winery_shop/misc/time_conversion.dart';
import '../misc/enums.dart';

SalesOrder getOrderFromJson(Map<String, dynamic> str) =>
    SalesOrder.fromJson(str);

Map<String, dynamic> orderToJson(SalesOrder data) => data.toJson();

Map<String, dynamic> creditOrderToJson(SalesOrder data) => data.toJson();

class SalesOrder {
  int id = -1;
  Map<String, int> products = {};
  double total = 0.0, discount = 0.0, netTotal = 0.0, grossTotal = 0.0;

  String remarks = Remarks.cash.name.toString(),
      type = Type.store.name.toString(),
      customerDetail = '';
  bool paid = false;
  late var userId;
  DateTime createdAt = DateTime.now();

  SalesOrder({
    required this.id,
    required this.userId,
    required this.products,
    required this.total,
    required this.discount,
    required this.netTotal,
    required this.grossTotal,
    required this.remarks,
    required this.type,
    required this.createdAt,
  });

  SalesOrder.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['by'];
    products = {
      for (String v in json["items"])
        v.split(':')[0]: int.parse(v.split(':')[1].toString()),
    };
    total = double.parse(json['total'].toString());
    discount = double.parse(json['discount'].toString());
    createdAt = DateTime.parse(utcToNepaliString(json['created_at']));
    netTotal = double.parse(json['net_total'].toString());
    grossTotal = double.parse((json['gross_total'] ?? 0.0).toString());
    remarks = (getRemark(json['remarks']) == Remarks.others)
        ? json['remarks'].toString()
        : getRemark(json['remarks'].toString()).name;
    type = getType(json['type'].toString()).name;
    customerDetail = (json['customer_detail'] ?? '');
    paid = json['paid'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final order = <String, dynamic>{};
    order['items'] = products.toString();
    order['total'] = total.toString();
    order['discount'] = discount.toString();
    order['net_total'] = netTotal.toString();
    order['gross_total'] = grossTotal.toString();
    order['by'] = userId;
    order['remarks'] = remarks.toString();
    order['type'] = type.toString();
    return order;
  }

  Map<String, dynamic> creditToJson() {
    final order = <String, dynamic>{};
    order['items'] = products.toString();
    order['total'] = total.toString();
    order['discount'] = discount.toString();
    order['net_total'] = netTotal.toString();
    order['gross_total'] = grossTotal.toString();
    order['by'] = userId;
    order['remarks'] = remarks.toString();
    order['type'] = type.toString();
    order['customer_detail'] = customerDetail.toString();
    order['paid'] = paid.toString();
    return order;
  }
}

Remarks getRemark(String remark) {
  switch (remark) {
    case 'cash':
      return Remarks.cash;
    case 'fonepay':
      return Remarks.fonepay;
    case 'credit':
      return Remarks.credit;
    default:
      return Remarks.others;
  }
}

Type getType(String type) {
  switch (type.toLowerCase()) {
    case 'lc':
      return Type.lc;
    case 'delivery':
      return Type.delivery;
    default:
      return Type.store;
  }
}
