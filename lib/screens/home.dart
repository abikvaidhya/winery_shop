import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/components/loading_animations.dart';
import '../controllers/account.dart';
import '../screens/components/home_drawer.dart';
import '../screens/sales_order.dart';
import '../controllers/categories.dart';
import '../controllers/inventory.dart' as controller_inventory;
import '../models/category.dart';
import '../screens/components/category_tile.dart';
import '../screens/components/products_tile.dart';
import '../controllers/cart.dart';
import '../misc/dependencies.dart';
import 'login.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final searchKey = GlobalKey<FormState>();
  final sb = SB.instance.supabase.client; // supabase instance
  Account account = Get.find<Account>(); // account controller
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );
  Categories categories = Get.put(Categories(), permanent: true);
  Cart cart = Get.put(Cart(), permanent: true);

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
      drawer: SafeArea(
        child: Drawer(
          child:
              (account.userRole.value.customer || account.userRole.value.sales)
              ? IconButton(
                  icon: Icon(Icons.logout),
                  onPressed: () {
                    SB.instance.supabase.client.auth.signOut();
                    Get.offAll(() => Login());
                  },
                )
              : HomeDrawer(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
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
                                inventory.resetInventory();
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onFieldSubmitted: (v) {
                            if (v.trim().isNotEmpty) {
                              inventory.fetchProducts();
                            } else {
                              inventory.resetInventory();
                            }
                          },
                          onTap: inventory.resetInventory,
                          onTapOutside: (v) {
                            if (inventory.searchController.value.text
                                .trim()
                                .isNotEmpty) {
                              inventory.fetchProducts();
                            } else {
                              inventory.resetInventory();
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
                    categories.loadingCategories.value ||
                        inventory.loading.value
                    ? Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: [for (int i = 0; i <= 7; i++) TileShimmer()],
                      )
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
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (Category i in categories.categories.where(
                            (cat) => cat.show,
                          ))
                            CategoryTile(category: i),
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
