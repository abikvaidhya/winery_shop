import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/components/category_chips.dart';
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

  // _showSortSheet() {
  //   Get.bottomSheet(
  //     backgroundColor: CupertinoColors.white,
  //     SizedBox(
  //       height: 300,
  //       child: Column(
  //         spacing: 10,
  //         children: [
  //           SizedBox.shrink(),
  //           Text('Sort by', style: TextStyle(fontSize: 18)),
  //           Expanded(
  //             child: ListView(
  //               padding: EdgeInsets.symmetric(horizontal: 15),
  //               children: [
  //                 Obx(
  //                   () => ListTile(
  //                     onTap: () {
  //                       inventory.filterBy(Filter.stockAsc);
  //                       inventory.sortList();
  //                     },
  //                     leading: Icon(
  //                       (inventory.filterBy.value != Filter.stockAsc)
  //                           ? CupertinoIcons.square
  //                           : CupertinoIcons.checkmark_square,
  //                     ),
  //                     title: Text('QTY ascendant'),
  //                     trailing: Icon(CupertinoIcons.down_arrow),
  //                   ),
  //                 ),
  //                 Obx(
  //                   () => ListTile(
  //                     onTap: () {
  //                       inventory.filterBy(Filter.stockDesc);
  //                       inventory.sortList();
  //                     },
  //                     leading: Icon(
  //                       (inventory.filterBy.value != Filter.stockDesc)
  //                           ? CupertinoIcons.square
  //                           : CupertinoIcons.checkmark_square,
  //                     ),
  //                     title: Text('QTY descendant'),
  //                     trailing: Icon(CupertinoIcons.up_arrow),
  //                   ),
  //                 ),
  //                 Obx(
  //                   () => ListTile(
  //                     onTap: () {
  //                       inventory.filterBy(Filter.mrpAsc);
  //                       inventory.sortList();
  //                     },
  //                     leading: Icon(
  //                       (inventory.filterBy.value != Filter.mrpAsc)
  //                           ? CupertinoIcons.square
  //                           : CupertinoIcons.checkmark_square,
  //                     ),
  //                     title: Text('MRP ascendant'),
  //                     trailing: Icon(CupertinoIcons.down_arrow),
  //                   ),
  //                 ),
  //                 Obx(
  //                   () => ListTile(
  //                     onTap: () {
  //                       inventory.filterBy(Filter.mrpDesc);
  //                       inventory.sortList();
  //                     },
  //                     leading: Icon(
  //                       (inventory.filterBy.value != Filter.mrpDesc)
  //                           ? CupertinoIcons.square
  //                           : CupertinoIcons.checkmark_square,
  //                     ),
  //                     title: Text('MRP descendant'),
  //                     trailing: Icon(CupertinoIcons.up_arrow),
  //                   ),
  //                 ),
  //                 Obx(
  //                   () => ListTile(
  //                     onTap: () {
  //                       inventory.filterBy(Filter.retailAsc);
  //                       inventory.sortList();
  //                     },
  //                     leading: Icon(
  //                       (inventory.filterBy.value != Filter.retailAsc)
  //                           ? CupertinoIcons.square
  //                           : CupertinoIcons.checkmark_square,
  //                     ),
  //                     title: Text('Retail ascendant'),
  //                     trailing: Icon(CupertinoIcons.down_arrow),
  //                   ),
  //                 ),
  //                 Obx(
  //                   () => ListTile(
  //                     onTap: () {
  //                       inventory.filterBy(Filter.retailDesc);
  //                       inventory.sortList();
  //                     },
  //                     leading: Icon(
  //                       (inventory.filterBy.value != Filter.retailDesc)
  //                           ? CupertinoIcons.square
  //                           : CupertinoIcons.checkmark_square,
  //                     ),
  //                     title: Text('Retail descendant'),
  //                     trailing: Icon(CupertinoIcons.up_arrow),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //     isDismissible: true,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.only(
  //         topLeft: Radius.circular(20),
  //         topRight: Radius.circular(20),
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      margin: EdgeInsets.all(10),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Inventory Report',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                ),
                IconButton(
                  onPressed: () => Get.to(() => ProductDetail()),
                  icon: Icon(CupertinoIcons.add),
                ),
              ],
            ),
            Obx(
              () => Text(
                'Total items: ${inventory.filteredList.length}',
                style: TextStyle(fontSize: 18),
              ),
            ),

            // category chips
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemBuilder: (BuildContext context, int index) {
                  Category i = categories.categories[index];
                  return CategoryChips(category: i, isInventory: true);
                },
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(width: 10);
                },
                itemCount: categories.categories.length,
              ),
            ),

            // product detail labels
            Row(
              children: [
                Expanded(
                  flex: 2,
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
                  child: GestureDetector(
                    onTap: () {
                      if (inventory.filterBy.value == Filter.mrpAsc) {
                        inventory.filterBy(Filter.mrpDesc);
                      } else {
                        inventory.filterBy(Filter.mrpAsc);
                      }
                      inventory.sortList();
                    },
                    child: Obx(
                      () => Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'MRP',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (inventory.filterBy.value == Filter.mrpAsc)
                            Icon(CupertinoIcons.down_arrow)
                          else if (inventory.filterBy.value == Filter.mrpDesc)
                            Icon(CupertinoIcons.up_arrow),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (inventory.filterBy.value == Filter.retailAsc) {
                        inventory.filterBy(Filter.retailDesc);
                      } else {
                        inventory.filterBy(Filter.retailAsc);
                      }
                      inventory.sortList();
                    },
                    child: Obx(
                      () => Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'COST',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (inventory.filterBy.value == Filter.retailAsc)
                            Icon(CupertinoIcons.down_arrow)
                          else if (inventory.filterBy.value ==
                              Filter.retailDesc)
                            Icon(CupertinoIcons.up_arrow),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (inventory.filterBy.value == Filter.stockAsc) {
                        inventory.filterBy(Filter.stockDesc);
                      } else {
                        inventory.filterBy(Filter.stockAsc);
                      }
                      inventory.sortList();
                    },
                    child: Obx(
                      () => Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'STOCK QTY',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (inventory.filterBy.value == Filter.stockAsc)
                            Icon(CupertinoIcons.down_arrow)
                          else if (inventory.filterBy.value == Filter.stockDesc)
                            Icon(CupertinoIcons.up_arrow),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 40),
              ],
            ),
            Divider(thickness: 1),

            // products table
            Expanded(
              child: Obx(
                () => (inventory.loading.value)
                    ? Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        physics: AlwaysScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: inventory.filteredList.length,
                        itemBuilder: (BuildContext context, int index) {
                          return SizedBox(
                            height: 50,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    inventory.filteredList[index].name,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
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
                                  child: Row(
                                    spacing: 5,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        CupertinoIcons.circle_fill,
                                        color:
                                            inventory
                                                    .filteredList[index]
                                                    .stock >
                                                5
                                            ? CupertinoColors.activeGreen
                                            : CupertinoColors.systemRed,
                                        size: 12,
                                      ),
                                      Text(
                                        '${inventory.filteredList[index].stock} units',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color:
                                              inventory
                                                      .filteredList[index]
                                                      .stock >=
                                                  2
                                              ? null
                                              : CupertinoColors.systemRed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                IconButton(
                                  onPressed: () => Get.to(
                                    () => ProductDetail(
                                      product: inventory.filteredList[index],
                                    ),
                                  ),
                                  icon: Icon(CupertinoIcons.ellipsis),
                                ),
                              ],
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
