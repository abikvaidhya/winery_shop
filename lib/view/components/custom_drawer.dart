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
class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  controller_home.Home home =
      Get.find<controller_home.Home>(); // home controller
  controller_account.Account account =
      Get.find<controller_account.Account>(); // account controller
  controller_inventory.Inventory inventory =
      Get.find<controller_inventory.Inventory>(); // inventory controller
  controller_category.Categories categories =
      Get.find<controller_category.Categories>(); // categories controller
  controller_cart.Cart cart =
      Get.find<controller_cart.Cart>(); // cart controller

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
            if (!account.userRole.value.customer)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: 20,
                    children: [
                      // POS
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              home.homeState(HomeState.home);
                              inventory.filterList();
                            },
                            child: CircleAvatar(
                              child: Icon(
                                home.homeState.value == HomeState.home
                                    ? CupertinoIcons.cart_fill
                                    : CupertinoIcons.cart,
                                fontWeight:
                                    home.homeState.value == HomeState.home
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

                      // inventory
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                home.homeState(HomeState.inventoryReport),
                            child: CircleAvatar(
                              child: Icon(
                                home.homeState.value ==
                                        HomeState.inventoryReport
                                    ? CupertinoIcons.cube_box_fill
                                    : CupertinoIcons.cube_box,
                                fontWeight:
                                    home.homeState.value ==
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
                                  home.homeState.value ==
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
                            onTap: () => home.homeState(HomeState.expenses),
                            child: CircleAvatar(
                              child: Icon(
                                CupertinoIcons.add,
                                fontWeight:
                                    home.homeState.value == HomeState.expenses
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Expenses',
                            style: TextStyle(
                              fontWeight:
                                  home.homeState.value == HomeState.expenses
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
                            onTap: () => home.homeState(HomeState.savings),
                            child: CircleAvatar(
                              child: Icon(
                                CupertinoIcons.money_dollar,
                                fontWeight:
                                    home.homeState.value == HomeState.savings
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            'Savings',
                            style: TextStyle(
                              fontWeight:
                                  home.homeState.value == HomeState.savings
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
                            onTap: () =>
                                home.homeState(HomeState.purchaseOrders),
                            child: CircleAvatar(
                              child: Icon(
                                home.homeState.value == HomeState.purchaseOrders
                                    ? CupertinoIcons.purchased_circle_fill
                                    : CupertinoIcons.purchased,
                                fontWeight:
                                    home.homeState.value ==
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
                                  home.homeState.value ==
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
                            onTap: () => home.homeState(HomeState.analytics),
                            child: CircleAvatar(
                              child: Icon(
                                home.homeState.value == HomeState.analytics
                                    ? CupertinoIcons.chart_bar_fill
                                    : CupertinoIcons.chart_bar,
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
                    ],
                  ),
                ),
              ),

            IconButton(
              icon: Icon(CupertinoIcons.person_alt),
              onPressed: () {
                if (account.userRole.value.customer) {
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
