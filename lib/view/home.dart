import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/supabase_storage.dart';
import '../misc/custom_theme_data.dart';
import '../view/components/customer/customer_home_product_list.dart';
import '../view/expense.dart';
import '../view/saving.dart';
import '../view/components/product_search_bar.dart';
import '../misc/enums.dart';
import '../view/profit_loss_report.dart';
import '../view/purchase_order.dart';
import '../view/components/mobile_home_drawer.dart';
import '../view/sales_order.dart';
import '../view/components/products_tile.dart';
import '../controllers/account.dart' as controller_account;
import '../controllers/home.dart' as controller_home;
import '../controllers/categories.dart' as controller_category;
import '../controllers/inventory.dart' as controller_inventory;
import '../controllers/cart.dart' as controller_cart;
import '../models/category.dart';
import 'components/category_chips.dart';
import 'components/custom_drawer.dart';
import 'inventory_report.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  controller_account.Account account =
      Get.find<controller_account.Account>(); // account controller
  controller_home.Home home = Get.put(
    controller_home.Home(),
  ); // home controller
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );
  controller_category.Categories categories = Get.put(
    controller_category.Categories(),
    permanent: true,
  );
  SupabaseStorage supabaseStorage = Get.put(SupabaseStorage(), permanent: true);
  controller_cart.Cart cart = Get.put(controller_cart.Cart(), permanent: true);

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // if (account.userRole.value.customer) {
      // inventory.filteredList.addAll(inventory.productBox.values.toList());
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (account.isMobile.value)
          ? AppBar(
              backgroundColor: Colors.brown.shade300,
              title: Text(
                'Winery POS',
                style: CustomThemeData.appThemeData.textTheme.labelMedium!
                    .copyWith(
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
              ),
              centerTitle: true,
              actions: [
                Obx(
                  () => (cart.cart.value.products.isNotEmpty)
                      ? GestureDetector(
                          onTap: () => Get.to(() => SalesOrder()),
                          child: Text(
                            'Cart Total: ${cart.cart.value.netTotal}',
                          ),
                        )
                      : SizedBox.shrink(),
                ),
                SizedBox(width: 15),
              ],
            )
          : null,
      drawer: (account.isMobile.value) ? MobileHomeDrawer() : null,
      body: Obx(
        () => Row(
          children: (account.isMobile.value)
              ? [
                  // inventory report
                  if (home.homeState.value == HomeState.inventoryReport)
                    Expanded(child: InventoryReport())
                  // profit loss report
                  else if (home.homeState.value == HomeState.analytics)
                    Expanded(child: ProfitLossReport())
                  else if (home.homeState.value == HomeState.purchaseOrders)
                    // purchase order
                    Expanded(child: PurchaseOrder())
                  else
                    Expanded(child: homeScaffold()),
                ]
              : [
                  CustomDrawer(),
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
                          else if (home.homeState.value ==
                              HomeState.purchaseOrders)
                            // purchase order
                            Expanded(child: PurchaseOrder())
                          else if (home.homeState.value == HomeState.expenses)
                            Expanded(child: Expense())
                          else if (home.homeState.value == HomeState.savings)
                            Expanded(child: Saving())
                          // Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.creditSalesOrders)
                          //   Spacer()
                          // else if (home.homeState.value == HomeState.podHistory)
                          //   Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.podPurchaseOrders)
                          //   Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.snacksHistory)
                          //   Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.snacksPurchaseOrders)
                          //   Spacer()
                          // home
                          else
                            Expanded(child: homeScaffold()),
                        ],
                      ),
                    ),
                  ),
                ],
        ),
      ),
    );
  }

  Widget homeScaffold() {
    return Row(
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
                  (!account.userRole.value.customer)
                      ?
                        // products
                        Expanded(
                          child: Column(
                            children: [
                              // search bar
                              Row(
                                children: [Expanded(child: ProductSearchBar())],
                              ),
                              // category chips
                              SizedBox(
                                height: 50,
                                child: ListView.separated(
                                  physics: AlwaysScrollableScrollPhysics(),
                                  scrollDirection: Axis.horizontal,
                                  shrinkWrap: true,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        Category i = categories.categories
                                            .where((cat) => cat.show)
                                            .toList()[index];

                                        return CategoryChips(category: i);
                                      },
                                  separatorBuilder:
                                      (BuildContext context, int index) {
                                        return SizedBox(width: 10);
                                      },
                                  itemCount: categories.categories
                                      .where((cat) => cat.show)
                                      .length,
                                ),
                              ),

                              // product list
                              Expanded(
                                child: Obx(
                                  () => ListView.builder(
                                    physics: AlwaysScrollableScrollPhysics(),
                                    itemCount: inventory.filteredList.length,
                                    shrinkWrap: true,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                          return ProductsTile(
                                            product:
                                                inventory.filteredList[index],
                                          );
                                        },
                                  ),
                                  // : SizedBox(),
                                ),
                              ),
                            ],
                          ),
                        )
                      :
                        // customer view
                        Expanded(child: CustomerHomeProductList()),
                ],
              ),
            ),
          ),
        ),

        // current cart section
        if (!account.isMobile.value)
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          Icon(CupertinoIcons.shopping_cart),
                          Text(
                            'Current Cart',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),

                      if (cart.cart.value.products.isNotEmpty)
                        Text(
                          cart.cart.value.netTotal.toStringAsFixed(1),
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),

                  // current cart details
                  Expanded(
                    child: Obx(
                      () => cart.cart.value.products.isEmpty
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  CupertinoIcons.shopping_cart,
                                  color: Colors.grey.shade300,
                                  size: 50,
                                ),
                                Text(
                                  'No items yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            )
                          : ListView.separated(
                              itemCount: cart.cart.value.products.length,
                              physics: AlwaysScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemBuilder: (BuildContext context, int index) {
                                return ListTile(
                                  tileColor: Colors.brown.shade100,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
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
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${cart.cart.value.products[index].mrp.toStringAsFixed(1)} x ${cart.cart.value.products[index].qty}\nItem total: ${(cart.cart.value.products[index].mrp * cart.cart.value.products[index].qty).toStringAsFixed(1)}',
                                  ),
                                  leading: IconButton(
                                    onPressed: () => cart.removeItem(
                                      product: cart.cart.value.products[index],
                                    ),
                                    icon: Icon(Icons.delete),
                                  ),
                                  trailing: IconButton(
                                    onPressed: () => cart.updateCart(
                                      product: cart.cart.value.products[index],
                                      add: false,
                                    ),
                                    icon: Icon(Icons.remove_circle_outline),
                                  ),
                                  onTap: () => cart.updateCart(
                                    product: cart.cart.value.products[index],
                                  ),
                                );
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                    return SizedBox(height: 20);
                                  },
                            ),
                    ),
                  ),
                  Obx(
                    () => (cart.cart.value.products.isNotEmpty)
                        ? ElevatedButton(
                            onPressed: () => Get.to(() => SalesOrder()),
                            child: Text(
                              'Cart',
                              style: CustomThemeData
                                  .appThemeData
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(color: Colors.brown),
                            ),
                          )
                        : SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
