import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/dealer.dart';
import '../../controllers/inventory.dart';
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
  Inventory inventory = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        inventory.searchController.value.clear();
        inventory.selectedDealer = widget.dealer.obs;
        inventory.fetchProducts();

        Get.to(
          () => ProductList(productQuery: widget.dealer.name),
        )!.whenComplete(() => inventory.selectedDealer = null.obs);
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
