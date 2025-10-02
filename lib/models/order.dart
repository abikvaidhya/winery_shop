Order getOrderFromJson(Map<String, dynamic> str) => Order.fromJson(str);

Map<String, dynamic> orderToJson(Order data) => data.toJson();

class Order {
  int id = -1;
  Map<String, int> products = {};
  double total = 0.0,
      discount = 0.0,
      discountAmount = 0.0,
      netTotal = 0.0,
      grossTotal = 0.0;

  String remarks = '', type = '';
  late var userId;

  Order({
    required this.id,
    required this.userId,
    required this.products,
    required this.total,
    required this.discount,
    required this.discountAmount,
    required this.netTotal,
    required this.grossTotal,
    required this.remarks,
    required this.type,
  });

  Order.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['by'];
    products = {for (var v in json["items"]) v[0]: int.parse(v[1].toString())};
    total = json['total'];
    discount = json['discount'];
    discountAmount = json['discount_amount'];
    netTotal = json['net_total'];
    grossTotal = json['gross_total'];
    remarks = json['remarks'];
    type = json['type'];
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
}

enum Payment { cash, credit, fonepay }

enum Type { delivery, store }
