import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/inventory.dart';

class InventoryReport extends StatefulWidget {
  const InventoryReport({super.key});

  @override
  State<InventoryReport> createState() => _InventoryReportState();
}

class _InventoryReportState extends State<InventoryReport> {
  Inventory inventory = Get.put(Inventory());

  @override
  void initState() {
    super.initState();
    inventory.fetchAllProducts();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<Inventory>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inventory Report'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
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
                                  (inventory.filterBy.value !=
                                          Filter.retailDesc)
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
            },
            icon: Icon(Icons.filter_alt_outlined),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Obx(
              () => Text(
                'Total items: ${inventory.allProducts.length}',
                style: TextStyle(fontSize: 18),
              ),
            ),
            Expanded(
              child: Obx(
                () => (inventory.loading.value)
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        physics: AlwaysScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: inventory.allProducts.length,
                        itemBuilder: (BuildContext context, int index) {
                          return ListTile(
                            title: Text(inventory.allProducts[index].name),
                            subtitle: Text(
                              'MRP: ${inventory.allProducts[index].mrp.toStringAsFixed(2)} | Retail: ${inventory.allProducts[index].retailPrice}',
                            ),
                            trailing: Text(
                              textAlign: TextAlign.center,
                              'Stock count: ${inventory.allProducts[index].stock.toString()}',
                            ),
                          );
                        },
                      ),
              ),
            ),
            SizedBox(height: 20,)

          ],
        ),
      ),
    );
  }
}
