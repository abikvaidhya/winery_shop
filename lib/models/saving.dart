Saving getSavingFromJson(Map<String, dynamic> str) => Saving.fromJson(str);

Map<String, dynamic> savingToJson(Saving data) => data.toJson();

class Saving {
  int id = (-1);
  double amount = 0.0;
  String to = 'jay manakamana';

  Saving({required this.id, required this.amount, required this.to});

  Saving.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    amount = json['amount'];
    to = json['to'];
  }

  Map<String, dynamic> toJson() {
    final order = <String, dynamic>{};
    // order['id'] = id.toString();
    order['amount'] = amount.toStringAsFixed(2);
    order['to'] = to.toString();
    return order;
  }
}
