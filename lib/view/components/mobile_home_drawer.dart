import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../controllers/account.dart';
import '../../controllers/cart.dart';
import '../../controllers/categories.dart';
import '../../controllers/home.dart';
import '../../controllers/inventory.dart';
import '../../misc/constants.dart';
import '../../misc/dependencies.dart';
import '../../misc/enums.dart';
import '../../misc/shared_functions.dart';
import '../purchase_order_report.dart';
import '../sales_order_report.dart';
import 'pop_up_components.dart';

class MobileHomeDrawer extends StatelessWidget {
  MobileHomeDrawer({super.key});

  // supabase instance
  final sb = SB.instance.supabase.client;

  // home controller
  final Home homeController = Get.find<Home>();

  // account controller
  final Account accountController = Get.find<Account>();

  // inventory controller
  final Inventory inventoryController = Get.find<Inventory>();

  // categories controller
  final Categories categoriesController = Get.find<Categories>();

  // cart controller
  final Cart cartController = Get.find<Cart>();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ResponsiveBuilder(
        builder: (BuildContext context, SizingInformation screen) => Column(
          children: [
            (!accountController.userRole.value.customer &&
                    !accountController.userRole.value.sales)
                ? Expanded(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        SizedBox(height: 10),
                        ListTile(
                          leading: IconButton(
                            onPressed: () {
                              PopUpComponents().showQR();
                            },
                            icon: Icon(Icons.qr_code),
                          ),
                          trailing: IconButton(
                            onPressed: () {
                              categoriesController.fetchAllCategories();
                              inventoryController.resetInventory(fetch: true);
                              Get.back();
                            },
                            icon: Icon(Icons.download),
                          ),
                          title: Text(
                            sb.auth.currentUser!.email
                                .toString()
                                .replaceAll('@winery.com', '')
                                .capitalizeFirst!,
                          ),
                        ),

                        // POS
                        ListTile(
                          title: Text('POS'),
                          onTap: () {
                            homeController.homeState(HomeState.home);
                            inventoryController.filterList();
                            Get.back();
                          },
                        ),

                        // inventory
                        ExpansionTile(
                          title: Text('Inventory'),
                          children: <Widget>[
                            ListTile(
                              title: Text('Inventory Report'),
                              onTap: () {
                                homeController.homeState(
                                  HomeState.inventoryReport,
                                );
                                Get.back();
                              },
                            ),
                          ],
                        ),

                        // sales order
                        if (!accountController.userRole.value.customer &&
                            !accountController.userRole.value.sales)
                          ExpansionTile(
                            title: Text('Sales Orders'),
                            children: <Widget>[
                              ListTile(
                                title: Text('Sales Order Report'),
                                onTap: () => Get.to(() => SalesOrderReport()),
                              ),
                              ListTile(
                                title: Text('Credit Sales Order Report'),
                                onTap: () => Get.to(
                                  () => SalesOrderReport(isCredit: true),
                                ),
                              ),
                            ],
                          ),

                        // purchase order
                        if (!accountController.userRole.value.customer &&
                            !accountController.userRole.value.sales)
                          ExpansionTile(
                            title: Text('Purchase Orders'),
                            children: <Widget>[
                              ListTile(
                                title: Text('Purchase Order Report'),
                                onTap: () =>
                                    Get.to(() => PurchaseOrderReport()),
                              ),
                            ],
                          ),

                        // profit loss
                        if (!accountController.userRole.value.customer &&
                            !accountController.userRole.value.sales)
                          ExpansionTile(
                            title: Text('Profit/Loss Statements'),
                            children: <Widget>[
                              ListTile(
                                title: Text('P/L Report'),
                                onTap: () {
                                  homeController.homeState(HomeState.analytics);
                                  Get.back();
                                },
                                // => Get.to(() => ProfitLossReport()),
                              ),
                            ],
                          ),
                      ],
                    ),
                  )
                : Image.asset(logoNoBg),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                (accountController.userRole.value.customer ||
                        accountController.userRole.value.sales)
                    ? IconButton(
                        icon: Icon(CupertinoIcons.person_alt),
                        onPressed: () {
                          if (accountController.userRole.value.customer) {
                            SharedFunctions().loginPopUp(context: context);
                          } else {
                            SharedFunctions().accountPopUp();
                          }
                        },
                      )
                    : IconButton(
                        icon: Icon(Icons.logout),
                        onPressed: () {
                          accountController.logout();
                          // setState(() {
                          categoriesController.fetchAllCategories();
                          inventoryController.initializeInventoryHiveBox();
                          cartController.clearCart(home: true);
                          accountController.userId.value.clear();
                          accountController.password.value.clear();
                          // });
                          Get.back();
                        },
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
