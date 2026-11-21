import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/inventory.dart';
import '../../models/dealer.dart' as model_dealer;
import '../product_list.dart';
import '../purchase_order_report.dart';

class DealerTile extends StatelessWidget {
  DealerTile({super.key, required this.dealer});

  // dealer model
  final model_dealer.Dealer dealer;

  // inventory controller
  final Inventory inventoryController = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(
        dealer.name,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      ),
      children: <Widget>[
        ListTile(
          onTap: () {
            inventoryController.selectedDealer = dealer.obs;
            Get.to(() => ProductList(productQuery: dealer.name));
          },
          leading: Icon(Icons.inventory),
          title: Text('Total Items'),
          subtitle: Text('${dealer.stock}'),
          trailing: Icon(Icons.visibility),
        ),
        ListTile(
          leading: Icon(Icons.call),
          title: Text('Contact'),
          subtitle: Text(dealer.contact),
        ),
        ListTile(
          onTap: () => Get.to(
            () => PurchaseOrderReport(
              dealer: dealer.name,
              isSnacks: dealer.type.isCaseInsensitiveContains('snacks'),
              isPods: dealer.type.isCaseInsensitiveContains('pods'),
            ),
          ),
          leading: Icon(Icons.history),
          title: Text('Purchase Orders'),
          trailing: Icon(Icons.visibility),
        ),
      ],
    );
  }
}
