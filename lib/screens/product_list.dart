import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/inventory.dart';
import 'package:winery_shop/screens/components/loading_animations.dart';
import 'package:winery_shop/screens/sales_order.dart';
import '../controllers/account.dart';
import '../misc/constants.dart';
import '../misc/enums.dart';
import '../screens/components/products_tile.dart';
import '../controllers/cart.dart' as controller_cart;

class ProductList extends StatefulWidget {
  const ProductList({super.key, required this.productQuery});

  final String productQuery;

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  final searchKey = GlobalKey<FormState>();
  Inventory inventory = Get.find<Inventory>(); // inventory controller
  controller_cart.Cart cart =
      Get.find<controller_cart.Cart>(); // cart controller
  Account account = Get.find<Account>(); // account controller

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsFlutterBinding.ensureInitialized();
    initialize();
  }

  initialize() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      inventory.searchController.value.clear();
      inventory.fetchProducts();
    });
  }

  @override
  dispose() {
    super.dispose();
    inventory.selectedDealer = null.obs;
    inventory.selectedCategory = null.obs;
  }

  // product sort option bottom sheet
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
                        inventory.filterBy(Filter.mrpAsc);
                        inventory.sortList();
                        Get.back();
                      },
                      leading: Icon(
                        (inventory.filterBy.value != Filter.mrpAsc)
                            ? Icons.check_box_outline_blank
                            : Icons.check_box,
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
                        Get.back();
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
                        Get.back();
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
                        Get.back();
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
        title: Text(widget.productQuery),
        actions: (account.userRole.value.sales)
            ? []
            : [
                Obx(() => Text('Cart Total: ${cart.cart.value.netTotal}')),
                SizedBox(width: 15),
                IconButton(
                  onPressed: () => Get.off(() => SalesOrder()),
                  icon: Icon(Icons.shopping_cart, size: 35),
                ),
              ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Column(
            spacing: 20,
            children: [
              Row(
                spacing: 10,
                children: [
                  if (inventory.selectedCategory.value != null)
                    SvgPicture.asset(
                      '$assetsFolder/$imageFolder/${inventory.selectedCategory.value!.name}.svg',
                      fit: BoxFit.contain,
                      height: 60,
                    ),

                  // search box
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
                                inventory.resetInventory();
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onFieldSubmitted: (val) => inventory.fetchProducts(),
                          onTapOutside: (val) => inventory.fetchProducts(),
                        ),
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: _showSortSheet,
                    icon: Icon(Icons.filter_list_rounded),
                  ),
                ],
              ),
              Obx(
                () => inventory.loading.value
                    ? ListView.separated(
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: 7,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return ListTileShimmer();
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return SizedBox(height: 20);
                        },
                      )
                    : ListView.separated(
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: inventory.filteredList.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return ProductsTile(
                            product: inventory.filteredList[index],
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return SizedBox(height: 20);
                        },
                      ),
              ),
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
