import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inventory.dart' as controller_inventory;
import '../controllers/dealer.dart' as controller_dealer;
import '../screens/product_detail.dart';
import 'components/products_tile.dart';

class Inventory extends StatefulWidget {
  const Inventory({super.key});

  @override
  State<Inventory> createState() => _InventoryState();
}

class _InventoryState extends State<Inventory> {
  final searchKey = GlobalKey<FormState>();
  controller_inventory.Inventory inventory =
      Get.find<controller_inventory.Inventory>();
  controller_dealer.Dealer dealers = Get.put(controller_dealer.Dealer());

  @override
  void dispose() {
    super.dispose();
    inventory.filteredList.clear();
    Get.delete<controller_dealer.Dealer>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Get.to(() => ProductDetail())!.whenComplete(() {});
            },
            icon: Icon(Icons.add, size: 25),
          ),
        ],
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
                          controller: inventory.searchController.value,
                          decoration: InputDecoration(
                            hintText: 'Item name',
                            labelText: 'Search',
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                            suffix: IconButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                inventory.searchController.value.clear();
                                inventory.filteredList.clear();
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onFieldSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              inventory.fetchProducts();
                            } else {
                              inventory.filteredList.clear();
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Obx(
                () => (inventory.loading.value)
                    ? Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        padding: EdgeInsets.only(bottom: 20),
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: inventory.filteredList.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return ProductsTile(
                            product: inventory.filteredList[index],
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
