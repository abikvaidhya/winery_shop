import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/custom_theme_data.dart';
import '../view/purchase_order_report.dart';
import '../controllers/dealer.dart';
import '../controllers/inventory.dart';
import '../models/dealer.dart' as model_dealer;
import 'product_list.dart';

class DealerDetail extends StatefulWidget {
  const DealerDetail({
    super.key,
    required this.dealer,
    this.isPods = false,
    this.isSnacks = false,
  });

  final model_dealer.Dealer dealer;
  final bool isPods, isSnacks;

  @override
  State<DealerDetail> createState() => _DealerDetailState();
}

class _DealerDetailState extends State<DealerDetail> {
  Dealer dealer = Get.find<Dealer>();
  Inventory inventory = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.dealer.name,
          style: CustomThemeData.appThemeData.textTheme.labelMedium!.copyWith(
            fontWeight: FontWeight.w600,
            color: CupertinoColors.white,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Center(child: Icon(Icons.list)),
        onPressed: () {
          inventory.selectedDealer = widget.dealer.obs;
          Get.to(() => ProductList(productQuery: widget.dealer.name));
        },
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Column(
            spacing: 10,
            children: [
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
                onTap: () {
                  Get.to(
                    () => PurchaseOrderReport(
                      dealer: widget.dealer.name,
                      isSnacks: widget.dealer.type.isCaseInsensitiveContains(
                        'snacks',
                      ),
                      isPods: widget.dealer.type.isCaseInsensitiveContains(
                        'pods',
                      ),
                    ),
                  );
                },
                leading: Icon(Icons.refresh),
                title: Text('Purchase Orders'),
                trailing: Icon(Icons.visibility),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
