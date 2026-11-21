class ChartData {
  String name = '';
  int qty = 0;
  double rate = 0.0, price = 0.0;

  ChartData({
    required this.name,
    required this.qty,
    this.rate = 0.0,
    this.price = 0.0,
  });
}
