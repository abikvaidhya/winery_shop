import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/components/dealer_tile.dart';
import 'package:winery_shop/screens/components/loading_animations.dart';
import '../controllers/dealer.dart' as controller_dealer;
import '../controllers/inventory.dart';
import '../misc/enums.dart';

class DealerList extends StatefulWidget {
  const DealerList({super.key});

  @override
  State<DealerList> createState() => _DealerListState();
}

class _DealerListState extends State<DealerList> {
  controller_dealer.Dealer dealers = Get.put(controller_dealer.Dealer());
  Inventory inventory = Get.find<Inventory>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    dealers.getDealers();
  }

  @override
  void dispose() {
    // TODO: implement dispose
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
                        dealers.filterBy(Filter.stockAsc);
                        dealers.sortList();
                      },
                      leading: Icon(
                        (dealers.filterBy.value != Filter.stockAsc)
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
                        dealers.filterBy(Filter.stockDesc);
                        dealers.sortList();
                      },
                      leading: Icon(
                        (dealers.filterBy.value != Filter.stockDesc)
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
                        dealers.filterBy(Filter.nameAsc);
                        dealers.sortList();
                      },
                      leading: Icon(
                        (dealers.filterBy.value != Filter.nameAsc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Name ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        dealers.filterBy(Filter.mrpDesc);
                        dealers.sortList();
                      },
                      leading: Icon(
                        (dealers.filterBy.value != Filter.mrpDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Name descendant'),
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
      body: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        margin: EdgeInsets.all(10),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              spacing: 20,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        IconButton(
                          onPressed: Get.back,
                          icon: Icon(CupertinoIcons.back),
                        ),
                        Text(
                          'DEALERS',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    IconButton(
                      onPressed: _showSortSheet,
                      icon: Icon(Icons.filter_alt_outlined),
                    ),
                  ],
                ),
                Obx(
                  () => (dealers.loadingDealers.value)
                      ? ListView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: 7,
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) =>
                              ListTileShimmer(),
                        )
                      : ListView.separated(
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: dealers.filteredDealers.length,
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) {
                            dealers.filteredDealers[index].stock = inventory
                                .productBox
                                .values
                                .where(
                                  (p) =>
                                      p.dealer.toLowerCase() ==
                                      dealers.filteredDealers[index].name
                                          .toLowerCase(),
                                )
                                .toList()
                                .length;
                            return DealerTile(
                              dealer: dealers.filteredDealers[index],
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
      ),
    );
  }
}
