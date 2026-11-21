import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/shared_functions.dart';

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
      child: Obx(
        () => Column(
          children: [
            Image.asset(logoNoBg),
            if (!accountController.userRole.value.customer)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: 20,
                    children: [
                      // home
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              homeController.homeState(HomeState.home);
                              // inventoryController.selectedDealer(null);
                              // inventoryController.filterList();
                            },
                            child: CircleAvatar(
                              child: Icon(
                                homeController.homeState.value == HomeState.home
                                    ? CupertinoIcons.house_fill
                                    : CupertinoIcons.house,
                                fontWeight:
                                    homeController.homeState.value ==
                                        HomeState.home
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Home',
                            style: TextStyle(
                              fontWeight:
                                  homeController.homeState.value ==
                                      HomeState.home
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      // POS
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              homeController.homeState(HomeState.pos);
                              inventoryController.selectedDealer(null);
                              inventoryController.filterList();
                            },
                            child: CircleAvatar(
                              child: Icon(
                                homeController.homeState.value == HomeState.pos
                                    ? CupertinoIcons.cart_fill
                                    : CupertinoIcons.cart,
                                fontWeight:
                                    homeController.homeState.value ==
                                        HomeState.pos
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'POS',
                            style: TextStyle(
                              fontWeight:
                                  homeController.homeState.value ==
                                      HomeState.pos
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      // inventory
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () => homeController.homeState(
                              HomeState.inventoryReport,
                            ),
                            child: CircleAvatar(
                              child: Icon(
                                homeController.homeState.value ==
                                        HomeState.inventoryReport
                                    ? CupertinoIcons.cube_box_fill
                                    : CupertinoIcons.cube_box,
                                fontWeight:
                                    homeController.homeState.value ==
                                        HomeState.inventoryReport
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Stock',
                            style: TextStyle(
                              fontWeight:
                                  homeController.homeState.value ==
                                      HomeState.inventoryReport
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      // credit sales orders report
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.to(() => SalesOrderReport(isCredit: true));
                            },
                            child: CircleAvatar(
                              child: Icon(CupertinoIcons.flag),
                            ),
                          ),
                          Text('Credits'),
                        ],
                      ),

                      // PODs sales orders report
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Get.to(() => SalesOrderReport(isPods: true));
                            },
                            child: CircleAvatar(
                              child: Icon(CupertinoIcons.flame),
                            ),
                          ),
                          Text('PODs'),
                        ],
                      ),

                      // expenses
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                homeController.homeState(HomeState.expenses),
                            child: CircleAvatar(
                              child: Icon(
                                CupertinoIcons.add,
                                fontWeight:
                                    homeController.homeState.value ==
                                        HomeState.expenses
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Expenses',
                            style: TextStyle(
                              fontWeight:
                                  homeController.homeState.value ==
                                      HomeState.expenses
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      // savings
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                homeController.homeState(HomeState.savings),
                            child: CircleAvatar(
                              child: Icon(
                                CupertinoIcons.money_dollar,
                                fontWeight:
                                    homeController.homeState.value ==
                                        HomeState.savings
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Savings',
                            style: TextStyle(
                              fontWeight:
                                  homeController.homeState.value ==
                                      HomeState.savings
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      // dealers
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () => Get.to(() => DealerList()),
                            child: CircleAvatar(
                              child: Icon(CupertinoIcons.list_number),
                            ),
                          ),
                          Text('Dealers'),
                        ],
                      ),

                      // purchase orders
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () => homeController.homeState(
                              HomeState.purchaseOrders,
                            ),
                            child: CircleAvatar(
                              child: Icon(
                                homeController.homeState.value ==
                                        HomeState.purchaseOrders
                                    ? CupertinoIcons.purchased_circle_fill
                                    : CupertinoIcons.purchased,
                                fontWeight:
                                    homeController.homeState.value ==
                                        HomeState.purchaseOrders
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Purchase\nOrders',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight:
                                  homeController.homeState.value ==
                                      HomeState.purchaseOrders
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ],
                      ),

                      // profit/loss report
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                homeController.homeState(HomeState.analytics),
                            child: CircleAvatar(
                              child: Icon(
                                homeController.homeState.value ==
                                        HomeState.analytics
                                    ? CupertinoIcons.chart_bar_fill
                                    : CupertinoIcons.chart_bar,
                                fontWeight:
                                    homeController.homeState.value ==
                                        HomeState.analytics
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Analytics',
                            style: TextStyle(
                              fontWeight:
                                  homeController.homeState.value ==
                                      HomeState.analytics
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            IconButton(
              icon: Icon(CupertinoIcons.person_alt),
              onPressed: () {
                if (accountController.userRole.value.customer) {
                  SharedFunctions().loginPopUp(context: context);
                } else {
                  SharedFunctions().accountPopUp();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
