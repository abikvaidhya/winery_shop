import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/inventory.dart';
import '../../models/dealer.dart' as model_dealer;
import '../product_list.dart';
import '../purchase_order_report.dart';

class DealerTile extends StatefulWidget {
  const DealerTile({super.key, required this.dealer});

  final model_dealer.Dealer dealer;

  @override
  State<DealerTile> createState() => _DealerTileState();
}

class _DealerTileState extends State<DealerTile> {
  Inventory inventory = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(
        widget.dealer.name,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      ),
      children: <Widget>[
        ListTile(
          onTap: () {
            inventory.selectedDealer = widget.dealer.obs;
            Get.to(() => ProductList(productQuery: widget.dealer.name));
          },
          leading: Icon(Icons.inventory),
          title: Text('Total Items'),
          subtitle: Text('${widget.dealer.stock}'),
          trailing: Icon(Icons.visibility),
        ),
        ListTile(
          leading: Icon(Icons.call),
          title: Text('Contact'),
          subtitle: Text(widget.dealer.contact),
        ),
        ListTile(
          onTap: () => Get.to(
            () => PurchaseOrderReport(
              dealer: widget.dealer.name,
              isSnacks: widget.dealer.type.isCaseInsensitiveContains('snacks'),
              isPods: widget.dealer.type.isCaseInsensitiveContains('pods'),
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
