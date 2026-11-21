Dealer getDealerFromJson(Map<String, dynamic> str) => Dealer.fromJson(str);

// Map<String, dynamic> dealerToJson(Dealer data) => data.toJson();

class Dealer {
  int id = -1,
      stock = 0;
  String name = '',
      contact = '',
      type = '';

  Dealer({
    required this.id,
    required this.stock,
    required this.name,
    required this.contact,
  });

  Dealer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    contact = json['contact'];
    type = json['type'];
    stock = 0;
  }
}
