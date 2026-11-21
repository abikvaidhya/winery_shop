import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/shared_functions.dart';
import 'package:winery_shop/view/components/drawer_item.dart';

import '../../controllers/account.dart' as controller_account;
import '../../controllers/cart.dart' as controller_cart;
import '../../controllers/categories.dart' as controller_category;
import '../../controllers/home.dart' as controller_home;
import '../../controllers/inventory.dart' as controller_inventory;
import '../../misc/constants.dart';
import '../../misc/enums.dart';
import '../dealer_list.dart';
import '../sales_order_report.dart';

// for POS view in web/web app
class CustomDrawer extends StatelessWidget {
  CustomDrawer({super.key});

  // home controller
  final controller_home.Home homeController = Get.find<controller_home.Home>();

  // account controller
  final controller_account.Account accountController =
      Get.find<controller_account.Account>();

  // inventory controller
  final controller_inventory.Inventory inventoryController =
      Get.find<controller_inventory.Inventory>();

  // categories controller
  final controller_category.Categories categoriesController =
      Get.find<controller_category.Categories>();

  // cart controller
  final controller_cart.Cart cartController = Get.find<controller_cart.Cart>();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.brown.shade200,
      width: 100,
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Image.asset(logoNoBg),
          Expanded(
            child: SingleChildScrollView(
              child: Obx(
                () => Column(
                  spacing: 20,
                  children: [
                    // POS
                    DrawerItem(
                      icon: CupertinoIcons.cart,
                      iconFilled: CupertinoIcons.cart_fill,
                      label: 'Cart',
                      isCurrent:
                          homeController.homeState.value == HomeState.pos,
                      onTap: () {
                        homeController.homeState(HomeState.pos);
                        inventoryController.selectedDealer(null);
                        inventoryController.filterList();
                      },
                    ),

                    // inventory
                    DrawerItem(
                      icon: CupertinoIcons.cube_box,
                      iconFilled: CupertinoIcons.cube_box_fill,
                      label: 'Stock',
                      isCurrent:
                          homeController.homeState.value ==
                          HomeState.inventoryReport,
                      onTap: () {
                        homeController.homeState(HomeState.inventoryReport);
                      },
                    ),

                    // credit sales orders report
                    DrawerItem(
                      icon: CupertinoIcons.flag,
                      iconFilled: CupertinoIcons.flag_fill,
                      label: 'Credits',
                      onTap: () {
                        Get.to(() => SalesOrderReport(isCredit: true));
                      },
                      isCurrent:
                          homeController.homeState.value ==
                          HomeState.creditSalesOrders,
                    ),

                    // PODs sales orders report
                    DrawerItem(
                      icon: CupertinoIcons.flame,
                      iconFilled: CupertinoIcons.flame_fill,
                      label: 'PODs',
                      isCurrent:
                          homeController.homeState.value ==
                          HomeState.podHistory,
                      onTap: () {
                        Get.to(() => SalesOrderReport(isPods: true));
                      },
                    ),

                    // expenses
                    DrawerItem(
                      icon: CupertinoIcons.add,
                      iconFilled: CupertinoIcons.add_circled_solid,
                      label: 'Expenses',
                      isCurrent:
                          homeController.homeState.value == HomeState.expenses,
                      onTap: () => homeController.homeState(HomeState.expenses),
                    ),

                    // savings
                    DrawerItem(
                      icon: CupertinoIcons.money_dollar,
                      iconFilled: CupertinoIcons.money_dollar,
                      label: 'Savings',
                      isCurrent:
                          homeController.homeState.value == HomeState.savings,
                      onTap: () => homeController.homeState(HomeState.savings),
                    ),

                    // dealers
                    DrawerItem(
                      icon: CupertinoIcons.list_number,
                      iconFilled: CupertinoIcons.list_number,
                      label: 'Dealers',
                      isCurrent:
                          homeController.homeState.value == HomeState.dealers,

                      onTap: () => Get.to(() => DealerList()),
                    ),

                    // purchase orders
                    DrawerItem(
                      icon: CupertinoIcons.purchased,
                      iconFilled: CupertinoIcons.purchased_circle_fill,
                      label: 'Purchase\nOrders',
                      isCurrent:
                          homeController.homeState.value ==
                          HomeState.purchaseOrders,

                      onTap: () =>
                          homeController.homeState(HomeState.purchaseOrders),
                    ),

                    // profit/loss report
                    DrawerItem(
                      icon: CupertinoIcons.chart_bar,
                      iconFilled: CupertinoIcons.chart_bar_fill,
                      label: 'Analytics',
                      isCurrent:
                          homeController.homeState.value == HomeState.analytics,
                      onTap: () =>
                          homeController.homeState(HomeState.analytics),
                    ),
                  ],
                ),
              ),
            ),
          ),

          IconButton(
            icon: Icon(CupertinoIcons.person_alt),
            onPressed: () {
              if (accountController.appSession == null) {
                SharedFunctions().loginPopUp(
                  context: context,
                  dismissible: false,
                );
              } else {
                SharedFunctions().accountPopUp();
              }
            },
          ),
        ],
      ),
    );
  }
}
