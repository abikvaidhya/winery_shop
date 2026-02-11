import 'sales_order.dart';
import '../misc/enums.dart';
import '../misc/time_conversion.dart';

CreditSalesOrder getOrderFromJson(Map<String, dynamic> str) =>
    CreditSalesOrder.fromJson(str);

Map<String, dynamic> creditOrderToJson(CreditSalesOrder data) => data.toJson();

class CreditSalesOrder {
  int id = -1;
  Map<String, int> products = {};
  double total = 0.0, discount = 0.0, netTotal = 0.0, grossTotal = 0.0;

  String remarks = Remarks.cash.toString(),
      type = Type.store.toString(),
      customerDetails = '';
  bool paid = false;

  late var userId;
  DateTime createdAt = DateTime.now();

  CreditSalesOrder({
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
    required this.customerDetails,
    required this.paid,
  });

  CreditSalesOrder.fromJson(Map<String, dynamic> json) {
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
    customerDetails = json['customer_detail'].toString();
    paid = json['paid'];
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
    order['customer_detail'] = customerDetails.toString();
    order['paid'] = paid.toString();
    return order;
  }
}
