import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../controllers/account.dart' as controller_account;
import '../controllers/cart.dart' as controller_cart;
import '../controllers/categories.dart' as controller_category;
import '../controllers/home.dart' as controller_home;
import '../controllers/inventory.dart' as controller_inventory;
import '../controllers/supabase_storage.dart';
import '../misc/custom_theme_data.dart';
import '../misc/enums.dart';
import '../models/category.dart';
import '../view/components/customer/customer_home_product_list.dart';
import '../view/components/mobile_home_drawer.dart';
import '../view/components/product_search_bar.dart';
import '../view/components/products_tile.dart';
import '../view/expense.dart';
import '../view/profit_loss_report.dart';
import '../view/purchase_order.dart';
import '../view/sales_order.dart';
import '../view/saving.dart';
import 'components/category_chips.dart';
import 'components/custom_drawer.dart';
import 'inventory_report.dart';

class Home extends StatelessWidget {
  Home({super.key});

  // account controller
  final controller_account.Account accountController =
      Get.find<controller_account.Account>();

  // home controller
  final controller_home.Home homeController = Get.put(controller_home.Home());

  // inventory controller
  final controller_inventory.Inventory inventoryController = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );

  // categories controller
  final controller_category.Categories categoriesController = Get.put(
    controller_category.Categories(),
    permanent: true,
  );

  // supabase controller
  final SupabaseStorage supabaseStorageController = Get.put(
    SupabaseStorage(),
    permanent: true,
  );

  // cart controller
  final controller_cart.Cart cartController = Get.put(
    controller_cart.Cart(),
    permanent: true,
  );

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (BuildContext context, SizingInformation sizingInformation) {
        // set device information
        accountController.isMobile.value =
            sizingInformation.deviceScreenType == DeviceScreenType.mobile;

        return Scaffold(
          appBar: (accountController.isMobile.value)
              ? AppBar(
                  backgroundColor: Colors.brown.shade300,
                  title: Text(
                    'Winery POS',
                    style: customThemeData(context).textTheme.labelMedium!
                        .copyWith(
                          fontWeight: FontWeight.w600,
                          color: CupertinoColors.white,
                        ),
                  ),
                  centerTitle: true,
                  actions: [
                    Obx(
                      () => (cartController.cart.value.products.isNotEmpty)
                          ? GestureDetector(
                              onTap: () => Get.to(() => SalesOrder()),
                              child: Text(
                                'Cart Total: ${cartController.cart.value.netTotal}',
                              ),
                            )
                          : SizedBox.shrink(),
                    ),
                    SizedBox(width: 15),
                  ],
                )
              : null,
          drawer: (accountController.isMobile.value)
              ? MobileHomeDrawer()
              : null,
          body: Obx(
            () => Row(
              children: (accountController.isMobile.value)
                  ? [
                      // inventory report
                      if (homeController.homeState.value ==
                          HomeState.inventoryReport)
                        Expanded(child: InventoryReport())
                      // profit loss report
                      else if (homeController.homeState.value ==
                          HomeState.analytics)
                        Expanded(child: ProfitLossReport())
                      else if (homeController.homeState.value ==
                          HomeState.purchaseOrders)
                        // purchase order
                        Expanded(child: PurchaseOrder())
                      else
                        Expanded(child: homeScaffold(context)),
                    ]
                  : [
                      CustomDrawer(),
                      Expanded(
                        child: Obx(
                          () => Row(
                            children: [
                              // inventory report
                              if (homeController.homeState.value ==
                                  HomeState.inventoryReport)
                                Expanded(child: InventoryReport())
                              // profit loss report
                              else if (homeController.homeState.value ==
                                  HomeState.analytics)
                                Expanded(child: ProfitLossReport())
                              else if (homeController.homeState.value ==
                                  HomeState.purchaseOrders)
                                // purchase order
                                Expanded(child: PurchaseOrder())
                              else if (homeController.homeState.value ==
                                  HomeState.expenses)
                                // expenses report
                                Expanded(child: Expense())
                              else if (homeController.homeState.value ==
                                  HomeState.savings)
                                // savings report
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
                                Expanded(child: homeScaffold(context)),
                            ],
                          ),
                        ),
                      ),
                    ],
            ),
          ),
        );
      },
    );
  }

  Widget homeScaffold(BuildContext context) {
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
                  (!accountController.userRole.value.customer)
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
                                        Category i = categoriesController
                                            .categories
                                            .where((cat) => cat.show)
                                            .toList()[index];

                                        return CategoryChips(category: i);
                                      },
                                  separatorBuilder:
                                      (BuildContext context, int index) {
                                        return SizedBox(width: 10);
                                      },
                                  itemCount: categoriesController.categories
                                      .where((cat) => cat.show)
                                      .length,
                                ),
                              ),

                              // product list
                              Expanded(
                                child: ListView.builder(
                                  physics: AlwaysScrollableScrollPhysics(),
                                  itemCount:
                                      inventoryController.filteredList.length,
                                  shrinkWrap: true,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        return ProductsTile(
                                          product: inventoryController
                                              .filteredList[index],
                                        );
                                      },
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
        if (!accountController.isMobile.value)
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

                      if (cartController.cart.value.products.isNotEmpty)
                        Text(
                          cartController.cart.value.netTotal.toStringAsFixed(1),
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),

                  // current cart details
                  Expanded(
                    child: Obx(
                      () => cartController.cart.value.products.isEmpty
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
                              itemCount:
                                  cartController.cart.value.products.length,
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
                                    cartController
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
                                    '${cartController.cart.value.products[index].mrp.toStringAsFixed(1)} x ${cartController.cart.value.products[index].qty}\nItem total: ${(cartController.cart.value.products[index].mrp * cartController.cart.value.products[index].qty).toStringAsFixed(1)}',
                                  ),
                                  leading: IconButton(
                                    onPressed: () => cartController.removeItem(
                                      product: cartController
                                          .cart
                                          .value
                                          .products[index],
                                    ),
                                    icon: Icon(Icons.delete),
                                  ),
                                  trailing: IconButton(
                                    onPressed: () => cartController.updateCart(
                                      product: cartController
                                          .cart
                                          .value
                                          .products[index],
                                      add: false,
                                    ),
                                    icon: Icon(Icons.remove_circle_outline),
                                  ),
                                  onTap: () => cartController.updateCart(
                                    product: cartController
                                        .cart
                                        .value
                                        .products[index],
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
                    () => (cartController.cart.value.products.isNotEmpty)
                        ? ElevatedButton(
                            onPressed: () => Get.to(() => SalesOrder()),
                            child: Text(
                              'Cart',
                              style: customThemeData(context)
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
