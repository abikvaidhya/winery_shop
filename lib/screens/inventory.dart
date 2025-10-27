import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inventory.dart' as controller_inventory;
import '../controllers/dealer.dart' as controller_dealer;
import '../screens/product_detail.dart';
import '../controllers/product.dart';
import 'components/products_tile.dart';

class Inventory extends StatefulWidget {
  const Inventory({super.key});

  @override
  State<Inventory> createState() => _InventoryState();
}

class _InventoryState extends State<Inventory> {
  final searchKey = GlobalKey<FormState>();
  Product productController = Get.find<Product>();
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
  );
  controller_dealer.Dealer dealers = Get.put(controller_dealer.Dealer());

  @override
  void dispose() {
    super.dispose();
    productController.products.clear();
    Get.delete<controller_inventory.Inventory>();
    Get.delete<controller_dealer.Dealer>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory'),
        centerTitle: true,
        // actions: [
        //   IconButton(
        //     onPressed: () => Get.to(() => ProductDetail()),
        //     icon: Icon(Icons.add, size: 25),
        //   ),
        // ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Column(
            spacing: 20,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.brown),
                      ),
                      child: Form(
                        key: searchKey,
                        child: TextFormField(
                          controller: productController.searchController.value,
                          decoration: InputDecoration(
                            hintText: 'Item name',
                            labelText: 'Search',
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                            suffix: IconButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                productController.searchController.value
                                    .clear();
                                productController.products.clear();
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onFieldSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              productController.fetchProducts();
                            } else {
                              productController.products.clear();
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Obx(
                () => ListView.separated(
                  padding: EdgeInsets.only(bottom: 20),
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: productController.products.length,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    return ProductsTile(
                      product: productController.products[index],
                      isInventory: true,
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(height: 20);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
