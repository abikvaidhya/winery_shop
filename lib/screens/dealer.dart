import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/components/dealer_tile.dart';
import '../controllers/dealer.dart' as controller_dealer;
import '../controllers/inventory.dart';
import '../misc/enums.dart';

class Dealer extends StatefulWidget {
  const Dealer({super.key});

  @override
  State<Dealer> createState() => _DealerState();
}

class _DealerState extends State<Dealer> {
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
      appBar: AppBar(
        title: Text('Dealers'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showSortSheet,
            icon: Icon(Icons.filter_alt_outlined),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: SingleChildScrollView(
          child: Obx(
            () => (dealers.loadingDealers.value)
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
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
                      return DealerTile(dealer: dealers.filteredDealers[index]);
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
