class Order {
  int id = -1;
  Map<String, int> products = {};
  double total = 0.0, discount = 0.0, discountAmount = 0.0, netTotal = 0.0;

  Payment payment = Payment.cash;

  Order({
    required this.id,
    required this.products,
    required this.total,
    required this.discount,
    required this.discountAmount,
    required this.netTotal,
    required this.payment,
  });

  Order.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    products = json['products'];
    total = json['total'];
    discount = json['discount'];
    discountAmount = json['discountAmount'];
    netTotal = json['netTotal'];
    payment = json['payment'];
  }

  Map<String, dynamic> toJson() {
    final order = <String, dynamic>{};

    order['id '] = id;
    order['name '] = products;
    order['total '] = total;
    order['discount '] = discount;
    order['discountAmount '] = discountAmount;
    order['netTotal '] = netTotal;
    order['payment '] = payment;

    return order;
  }
}

enum Payment { cash, credit, fonepay }

enum Type { delivery, store }
