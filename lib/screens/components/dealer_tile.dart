import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/dealer.dart';
import '../../controllers/product.dart';
import '../../models/dealer.dart' as model_dealer;
import '../product_list.dart';

class DealerTile extends StatefulWidget {
  const DealerTile({super.key, required this.dealer});

  final model_dealer.Dealer dealer;

  @override
  State<DealerTile> createState() => _DealerTileState();
}

class _DealerTileState extends State<DealerTile> {
  Dealer dealer = Get.find<Dealer>();
  Product product = Get.find<Product>();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        product.searchController.value.clear();
        product.fetchProducts(query: widget.dealer.name, isCategory: false);
        Get.to(() => ProductList(productQuery: widget.dealer.name));
      },
      title: SizedBox(
        height: 100,
        child: Center(
          child: Text(
            widget.dealer.name.capitalizeFirst!,
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      trailing: Text('${widget.dealer.stock}'),
    );
  }
}
