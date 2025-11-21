import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/components/home_drawer.dart';
import 'package:winery_shop/screens/sales_order.dart';
import '../controllers/categories.dart';
import '../controllers/inventory.dart' as controller_inventory;
import '../models/category.dart';
import '../screens/components/category_tile.dart';
import '../screens/components/products_tile.dart';
import '../controllers/cart.dart';
import '../misc/dependencies.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final searchKey = GlobalKey<FormState>();
  final sb = SB.instance.supabase.client; // supabase instance
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );
  Categories categories = Get.put(Categories(), permanent: true);
  Cart cart = Get.put(Cart(), permanent: true);

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    inventory.fetchAllProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Obx(
        () => (cart.cart.value.products.isNotEmpty)
            ? IconButton(
                onPressed: () => Get.to(() => SalesOrder()),
                icon: Icon(Icons.shopping_cart, size: 35),
              )
            : SizedBox.shrink(),
      ),
      appBar: AppBar(
        title: Text('Winery POS'),
        centerTitle: true,
        actions: [
          Obx(
            () => (cart.cart.value.products.isNotEmpty)
                ? Text('Cart Total: ${cart.cart.value.netTotal}')
                : SizedBox.shrink(),
          ),
          SizedBox(width: 15),
        ],
      ),
      drawer: SafeArea(child: Drawer(child: HomeDrawer())),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 20,
            children: [
              // search bar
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
                                // inventory.fetchAllProducts();
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onFieldSubmitted: (v) {
                            if (v.trim().isNotEmpty) {
                              inventory.fetchProducts();
                            } else {
                              inventory.filteredList.clear();
                            }
                          },
                          onTapOutside: (v) {
                            if (inventory.searchController.value.text
                                .trim()
                                .isNotEmpty) {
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

              // products
              Obx(
                () =>
                    inventory.loading.value ||
                        categories.loadingCategories.value
                    ? Center(child: CircularProgressIndicator())
                    : inventory.searchController.value.text.isNotEmpty
                    ? ListView.separated(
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
                      )
                    : Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (Category i in categories.categories.where(
                            (cat) => cat.show,
                          ))
                            CategoryTile(category: i.name),
                        ],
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
