import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dealer.dart' as controller_dealer;
import '../controllers/inventory.dart';
import '../misc/enums.dart';
import '../view/components/dealer_tile.dart';
import '../view/components/loading_animations.dart';

class DealerList extends StatelessWidget {
  DealerList({super.key});

  final controller_dealer.Dealer dealersController = Get.put(
    controller_dealer.Dealer(),
  );

  final Inventory inventoryController = Get.find<Inventory>();

  _showSortSheet(BuildContext context) {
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
              child: Obx(
                () => ListView(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  children: [
                    ListTile(
                      onTap: () {
                        dealersController.filterBy(Filter.stockAsc);
                        dealersController.sortList();
                      },
                      leading: Icon(
                        (dealersController.filterBy.value != Filter.stockAsc)
                            ? Icons.check_box_outline_blank
                            : Icons.check_box,
                      ),
                      title: Text('QTY ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                    ListTile(
                      onTap: () {
                        dealersController.filterBy(Filter.stockDesc);
                        dealersController.sortList();
                      },
                      leading: Icon(
                        (dealersController.filterBy.value != Filter.stockDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('QTY descendant'),
                      trailing: Icon(Icons.arrow_upward),
                    ),
                    ListTile(
                      onTap: () {
                        dealersController.filterBy(Filter.nameAsc);
                        dealersController.sortList();
                      },
                      leading: Icon(
                        (dealersController.filterBy.value != Filter.nameAsc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Name ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                    ListTile(
                      onTap: () {
                        dealersController.filterBy(Filter.mrpDesc);
                        dealersController.sortList();
                      },
                      leading: Icon(
                        (dealersController.filterBy.value != Filter.mrpDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Name descendant'),
                      trailing: Icon(Icons.arrow_upward),
                    ),
                  ],
                ),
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
    dealersController.getDealers();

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
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    IconButton(
                      onPressed: () => _showSortSheet(context),
                      icon: Icon(Icons.filter_alt_outlined),
                    ),
                  ],
                ),
                Obx(
                  () => (dealersController.loadingDealers.value)
                      ? ListView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: 7,
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) =>
                              ListTileShimmer(),
                        )
                      : ListView.separated(
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: dealersController.filteredDealers.length,
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) {
                            dealersController.filteredDealers[index].stock =
                                inventoryController.productBox.values
                                    .where(
                                      (p) =>
                                          p.dealer.toLowerCase() ==
                                          dealersController
                                              .filteredDealers[index]
                                              .name
                                              .toLowerCase(),
                                    )
                                    .toList()
                                    .length;
                            return DealerTile(
                              dealer: dealersController.filteredDealers[index],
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
