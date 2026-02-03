import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:graphic/graphic.dart';
import 'package:winery_shop/misc/enums.dart';
import 'package:winery_shop/screens/profit_loss_report.dart';
import 'package:winery_shop/screens/sales_order_report.dart';
import '../controllers/account.dart';
import '../controllers/home.dart' as controller_home;
import '../misc/constants.dart';
import '../screens/components/home_drawer.dart';
import '../screens/sales_order.dart';
import '../controllers/categories.dart';
import '../controllers/inventory.dart' as controller_inventory;
import '../models/category.dart';
import '../screens/components/products_tile.dart';
import '../controllers/cart.dart';
import '../misc/dependencies.dart';
import 'inventory_report.dart';
import 'login.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final searchKey = GlobalKey<FormState>();
  final sb = SB.instance.supabase.client; // supabase instance
  controller_home.Home home = Get.put(
    controller_home.Home(),
  ); // home controller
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
      backgroundColor: Colors.brown.shade100,
      // appBar: AppBar(
      //   backgroundColor: Colors.brown.shade300,
      //   title: Text('Winery POS'),
      //   centerTitle: true,
      //   actions: [
      //     Obx(
      //       () => (cart.cart.value.products.isNotEmpty)
      //           ? Text('Cart Total: ${cart.cart.value.netTotal}')
      //           : SizedBox.shrink(),
      //     ),
      //     SizedBox(width: 15),
      //   ],
      // ),
      // drawer: SafeArea(
      //   child: Drawer(
      //     child:
      //         (account.userRole.value.customer || account.userRole.value.sales)
      //         ? IconButton(
      //             icon: Icon(Icons.logout),
      //             onPressed: () {
      //               SB.instance.supabase.client.auth.signOut();
      //               Get.offAll(() => Login());
      //             },
      //           )
      //         : HomeDrawer(),
      //   ),
      // ),
      body: Row(
        children: [
          Container(
            color: Colors.brown.shade200,
            width: 90,
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Obx(
              () => Column(
                spacing: 20,
                children: [
                  Image.asset(logoNoBg),
                  Column(
                    children: [
                      GestureDetector(
                        onTap: () => home.homeState(HomeState.home),
                        child: CircleAvatar(
                          child: Icon(
                            CupertinoIcons.cart,
                            fontWeight: home.homeState.value == HomeState.home
                                ? FontWeight.w600
                                : null,
                          ),
                        ),
                      ),
                      Text(
                        'POS',
                        style: TextStyle(
                          fontWeight: home.homeState.value == HomeState.home
                              ? FontWeight.w600
                              : null,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      GestureDetector(
                        onTap: () => home.homeState(HomeState.inventoryReport),
                        child: CircleAvatar(
                          child: Icon(
                            CupertinoIcons.cube_box,
                            fontWeight:
                                home.homeState.value ==
                                    HomeState.inventoryReport
                                ? FontWeight.w600
                                : null,
                          ),
                        ),
                      ),
                      Text(
                        'Inventory',
                        style: TextStyle(
                          fontWeight:
                              home.homeState.value == HomeState.inventoryReport
                              ? FontWeight.w600
                              : null,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      GestureDetector(
                        onTap: () => home.homeState(HomeState.analytics),
                        child: CircleAvatar(
                          child: Icon(
                            CupertinoIcons.graph_square,
                            fontWeight:
                                home.homeState.value == HomeState.analytics
                                ? FontWeight.w600
                                : null,
                          ),
                        ),
                      ),
                      Text(
                        'Analytics',
                        style: TextStyle(
                          fontWeight:
                              home.homeState.value == HomeState.analytics
                              ? FontWeight.w600
                              : null,
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.logout),
                    onPressed: () {
                      SB.instance.supabase.client.auth.signOut();
                      Get.offAll(() => Login());
                    },
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Obx(
              () => Row(
                children: [
                  // inventory report
                  if (home.homeState.value == HomeState.inventoryReport)
                    Expanded(child: InventoryReport())
                  // profit loss report
                  else if (home.homeState.value == HomeState.analytics)
                    Expanded(child: ProfitLossReport())
                  else if (home.homeState.value == HomeState.purchaseOrders)
                    Spacer()
                  else if (home.homeState.value == HomeState.podHistory)
                    Spacer()
                  else if (home.homeState.value == HomeState.podPurchaseOrders)
                    Spacer()
                  else if (home.homeState.value == HomeState.snacksHistory)
                    Spacer()
                  else if (home.homeState.value ==
                      HomeState.snacksPurchaseOrders)
                    Spacer()
                  // home
                  else
                    Expanded(
                      child: Row(
                        children: [
                          // item section
                          Expanded(
                            child: Card(
                              elevation: 10,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              margin: EdgeInsets.all(10),
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  spacing: 20,
                                  children: [
                                    // search bar
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade200,
                                              borderRadius:
                                                  BorderRadius.circular(40),
                                            ),
                                            child: Form(
                                              key: searchKey,
                                              child: TextFormField(
                                                controller: inventory
                                                    .searchController
                                                    .value,
                                                decoration: InputDecoration(
                                                  maintainHintSize: false,
                                                  labelText: 'Search',
                                                  labelStyle: TextStyle(
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                  contentPadding:
                                                      EdgeInsets.symmetric(
                                                        horizontal: 40,
                                                        vertical: 15,
                                                      ),
                                                  border: InputBorder.none,
                                                  prefixIcon: Icon(
                                                    Icons.search,
                                                  ),
                                                  suffix: IconButton(
                                                    onPressed: () {
                                                      FocusManager
                                                          .instance
                                                          .primaryFocus
                                                          ?.unfocus();
                                                      inventory
                                                          .resetInventory();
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
                                                  if (inventory
                                                      .searchController
                                                      .value
                                                      .text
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

                                    // category chips
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        for (Category i
                                            in categories.categories.where(
                                              (cat) => cat.show,
                                            ))
                                          Obx(
                                            () => ChoiceChip(
                                              selectedColor:
                                                  Colors.brown.shade300,
                                              label: Text(i.name),
                                              selected:
                                                  (inventory
                                                          .selectedCategory
                                                          .value !=
                                                      null &&
                                                  inventory
                                                          .selectedCategory
                                                          .value! ==
                                                      i),
                                              onSelected: (v) {
                                                if (inventory
                                                        .selectedCategory
                                                        .value ==
                                                    null) {
                                                  inventory.selectedCategory =
                                                      i.obs;
                                                } else if (inventory
                                                        .selectedCategory
                                                        .value !=
                                                    i) {
                                                  inventory.selectedCategory(i);
                                                } else {
                                                  inventory.selectedCategory =
                                                      null.obs;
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

                                    // products
                                    Expanded(
                                      child: Obx(
                                        () =>
                                            inventory.selectedCategory.value ==
                                                    null &&
                                                inventory
                                                    .searchController
                                                    .value
                                                    .text
                                                    .isEmpty
                                            ? SizedBox()
                                            : ListView.builder(
                                                itemCount: inventory
                                                    .filteredList
                                                    .length,
                                                shrinkWrap: true,
                                                itemBuilder:
                                                    (
                                                      BuildContext context,
                                                      int index,
                                                    ) {
                                                      return ProductsTile(
                                                        product: inventory
                                                            .filteredList[index],
                                                      );
                                                    },
                                              ),
                                        // : SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // current cart section
                          Card(
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            margin: EdgeInsets.fromLTRB(0, 10, 10, 10),
                            child: Container(
                              width: 400,
                              padding: EdgeInsets.all(20),
                              child: Column(
                                spacing: 10,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        spacing: 10,
                                        children: [
                                          Icon(CupertinoIcons.shopping_cart),
                                          Text(
                                            'Current Cart',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // current cart details
                                  Expanded(
                                    child: Obx(
                                      () => cart.cart.value.products.isEmpty
                                          ? Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  CupertinoIcons.shopping_cart,
                                                  color: Colors.grey.shade300,
                                                  size: 50,
                                                ),
                                                Text(
                                                  'No items yet',
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            )
                                          : ListView.separated(
                                              itemCount: cart
                                                  .cart
                                                  .value
                                                  .products
                                                  .length,
                                              physics:
                                                  AlwaysScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              itemBuilder: (BuildContext context, int index) {
                                                return ListTile(
                                                  tileColor:
                                                      Colors.brown.shade100,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                  ),
                                                  contentPadding:
                                                      EdgeInsets.symmetric(
                                                        vertical: 5,
                                                        horizontal: 10,
                                                      ),
                                                  title: Text(
                                                    cart
                                                        .cart
                                                        .value
                                                        .products[index]
                                                        .name
                                                        .capitalizeFirst!,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  subtitle: Text(
                                                    '${cart.cart.value.products[index].mrp.toStringAsFixed(1)} x ${cart.cart.value.products[index].qty}\nItem total: ${(cart.cart.value.products[index].mrp * cart.cart.value.products[index].qty).toStringAsFixed(1)}',
                                                  ),
                                                  leading: IconButton(
                                                    onPressed: () =>
                                                        cart.removeItem(
                                                          product: cart
                                                              .cart
                                                              .value
                                                              .products[index],
                                                        ),
                                                    icon: Icon(Icons.delete),
                                                  ),
                                                  trailing: IconButton(
                                                    onPressed: () =>
                                                        cart.updateCart(
                                                          product: cart
                                                              .cart
                                                              .value
                                                              .products[index],
                                                          add: false,
                                                        ),
                                                    icon: Icon(
                                                      Icons
                                                          .remove_circle_outline,
                                                    ),
                                                  ),
                                                  onTap: () => cart.updateCart(
                                                    product: cart
                                                        .cart
                                                        .value
                                                        .products[index],
                                                  ),
                                                );
                                              },
                                              separatorBuilder:
                                                  (
                                                    BuildContext context,
                                                    int index,
                                                  ) {
                                                    return SizedBox(height: 20);
                                                  },
                                            ),
                                    ),
                                  ),
                                  Obx(
                                    () => (cart.cart.value.products.isNotEmpty)
                                        ? ElevatedButton(
                                            onPressed: () =>
                                                Get.to(() => SalesOrder()),
                                            child: Text('Cart'),
                                          )
                                        : SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
