import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/categories.dart';
import '../controllers/inventory.dart';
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
      inventory.filterList(inventory: true);
    });
  }

  @override
  dispose() {
    super.dispose();
    Get.delete<controller_dealer.Dealer>();
  }

  _showSortSheet() {
    Get.bottomSheet(
      backgroundColor: CupertinoColors.white,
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
                            ? CupertinoIcons.square
                            : CupertinoIcons.checkmark_square,
                      ),
                      title: Text('QTY ascendant'),
                      trailing: Icon(CupertinoIcons.down_arrow),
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
                            ? CupertinoIcons.square
                            : CupertinoIcons.checkmark_square,
                      ),
                      title: Text('QTY descendant'),
                      trailing: Icon(CupertinoIcons.up_arrow),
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
                            ? CupertinoIcons.square
                            : CupertinoIcons.checkmark_square,
                      ),
                      title: Text('MRP ascendant'),
                      trailing: Icon(CupertinoIcons.down_arrow),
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
                            ? CupertinoIcons.square
                            : CupertinoIcons.checkmark_square,
                      ),
                      title: Text('MRP descendant'),
                      trailing: Icon(CupertinoIcons.up_arrow),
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
                            ? CupertinoIcons.square
                            : CupertinoIcons.checkmark_square,
                      ),
                      title: Text('Retail ascendant'),
                      trailing: Icon(CupertinoIcons.down_arrow),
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
                            ? CupertinoIcons.square
                            : CupertinoIcons.checkmark_square,
                      ),
                      title: Text('Retail descendant'),
                      trailing: Icon(CupertinoIcons.up_arrow),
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
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      margin: EdgeInsets.all(10),
      // padding: EdgeInsets.all(20),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Text(
              'Inventory Report',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => Text(
                    'Total items: ${inventory.filteredList.length}',
                    style: TextStyle(fontSize: 18),
                  ),
                ),

                IconButton(
                  onPressed: _showSortSheet,
                  icon: Icon(Icons.filter_alt_outlined),
                ),
              ],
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

                        inventory.filterList(inventory: true);

                        debugPrint(
                          '>> filtered list count: ${inventory.filteredList.length}',
                        );
                        setState(() {});
                      },
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'PRODUCT NAME',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
                  ),
                ),
                Expanded(
                  child: Text(
                    'CATEGORY',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Text(
                    'MRP',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Text(
                    'COST',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Text(
                    'STOCK QTY',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            Divider(thickness: 1),
            Expanded(
              child: Obx(
                () => (inventory.loading.value)
                    ? Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        physics: AlwaysScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: inventory.filteredList.length,
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () => Get.to(
                              () => ProductDetail(
                                product: inventory.filteredList[index],
                              ),
                            ),
                            child: SizedBox(
                              height: 30,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      inventory.filteredList[index].name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      inventory.filteredList[index].category,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      inventory.filteredList[index].mrp
                                          .toStringAsFixed(2),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      '${inventory.filteredList[index].retailPrice}',
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      inventory.filteredList[index].stock
                                          .toString(),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) =>
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              child: Divider(thickness: 0.3),
                            ),
                      ),
              ),
            ),
            // SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
