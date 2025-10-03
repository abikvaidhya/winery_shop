class Dealer {
  int id = -1;
  String name = '', contact = '';

  Dealer({required this.id, required this.name, required this.contact});

  Dealer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    contact = json['contact'];
  }
}
