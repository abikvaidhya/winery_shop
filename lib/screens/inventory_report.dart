import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/categories.dart';
import 'package:winery_shop/controllers/inventory.dart';
import '../controllers/dealer.dart' as controller_dealer;
import '../misc/enums.dart';
import '../models/category.dart';
import 'product_detail.dart';

class InventoryReport extends StatefulWidget {
  const InventoryReport({super.key});

  @override
  State<InventoryReport> createState() => _InventoryReportState();
}

class _InventoryReportState extends State<InventoryReport> {
  Inventory inventory = Get.find<Inventory>();
  controller_dealer.Dealer dealers = Get.put(controller_dealer.Dealer());
  Categories categories = Get.find<Categories>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      inventory.filterList();
    });
  }

  @override
  dispose() {
    super.dispose();
    Get.delete<controller_dealer.Dealer>();
  }

  _showSortSheet() {
    Get.bottomSheet(
      backgroundColor: Colors.white,
      SizedBox(
        height: 300,
        child: Column(
          spacing: 10,
          children: [
            SizedBox.shrink(),
            Text('Sort by', style: TextStyle(fontSize: 18)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 15),
                children: [
                  Obx(
                    () => ListTile(
                      onTap: () {
                        inventory.filterBy(Filter.stockAsc);
                        inventory.sortList();
                      },
                      leading: Icon(
                        (inventory.filterBy.value != Filter.stockAsc)
                            ? Icons.check_box_outline_blank
                            : Icons.check_box,
                      ),
                      title: Text('QTY ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        inventory.filterBy(Filter.stockDesc);
                        inventory.sortList();
                      },
                      leading: Icon(
                        (inventory.filterBy.value != Filter.stockDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('QTY descendant'),
                      trailing: Icon(Icons.arrow_upward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        inventory.filterBy(Filter.mrpAsc);
                        inventory.sortList();
                      },
                      leading: Icon(
                        (inventory.filterBy.value != Filter.mrpAsc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('MRP ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        inventory.filterBy(Filter.mrpDesc);
                        inventory.sortList();
                      },
                      leading: Icon(
                        (inventory.filterBy.value != Filter.mrpDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('MRP descendant'),
                      trailing: Icon(Icons.arrow_upward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        inventory.filterBy(Filter.retailAsc);
                        inventory.sortList();
                      },
                      leading: Icon(
                        (inventory.filterBy.value != Filter.retailAsc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Retail ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        inventory.filterBy(Filter.retailDesc);
                        inventory.sortList();
                      },
                      leading: Icon(
                        (inventory.filterBy.value != Filter.retailDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Retail descendant'),
                      trailing: Icon(Icons.arrow_upward),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory Report'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showSortSheet,
            icon: Icon(Icons.filter_alt_outlined),
          ),
        ],
      ),
      // floatingActionButton: CircleAvatar(
      //   child: IconButton(
      //     onPressed: inventory.fetchAllProducts,
      //     icon: Icon(Icons.refresh),
      //   ),
      // ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Obx(
              () => Text(
                'Total items: ${inventory.filteredList.length}',
                style: TextStyle(fontSize: 18),
              ),
            ),

            // category chips
            Wrap(
              spacing: 10,
              runSpacing: 5,
              children: [
                for (Category r in categories.categories)
                  Obx(
                    () => ChoiceChip(
                      label: Text(r.name),
                      selected:
                          (inventory.selectedCategory.value != null &&
                          inventory.selectedCategory.value! == r),
                      onSelected: (v) {
                        if (inventory.selectedCategory.value == null) {
                          inventory.selectedCategory = r.obs;
                        } else if (inventory.selectedCategory.value != r) {
                          inventory.selectedCategory(r);
                        } else {
                          inventory.selectedCategory = null.obs;
                        }

                        inventory.filterList();

                        debugPrint(
                          '>> filtered list count: ${inventory.filteredList.length}',
                        );
                        setState(() {});
                      },
                    ),
                  ),
              ],
            ),

            Expanded(
              child: Obx(
                () => (inventory.loading.value)
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        physics: AlwaysScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: inventory.filteredList.length,
                        itemBuilder: (BuildContext context, int index) {
                          return ListTile(
                            onTap: () => Get.to(
                              () => ProductDetail(
                                product: inventory.filteredList[index],
                              ),
                            ),
                            title: Text(inventory.filteredList[index].name),
                            subtitle: Text(
                              'MRP: ${inventory.filteredList[index].mrp.toStringAsFixed(2)} | Retail: ${inventory.filteredList[index].retailPrice}',
                            ),
                            trailing: Text(
                              textAlign: TextAlign.center,
                              'Stock count: ${inventory.filteredList[index].stock.toString()}',
                            ),
                          );
                        },
                      ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
