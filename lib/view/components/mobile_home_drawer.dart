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
import '../profit_loss_report.dart';
import '../purchase_order_report.dart';
import '../sales_order_report.dart';
import 'pop_up_components.dart';

class MobileHomeDrawer extends StatefulWidget {
  const MobileHomeDrawer({super.key});

  @override
  State<MobileHomeDrawer> createState() => _MobileHomeDrawerState();
}

class _MobileHomeDrawerState extends State<MobileHomeDrawer> {
  final sb = SB.instance.supabase.client; // supabase instance
  Home home = Get.find<Home>(); // home controller
  Account account = Get.find<Account>(); // account controller
  Inventory inventory = Get.find<Inventory>(); // inventory controller
  Categories categories = Get.find<Categories>(); // categories controller
  Cart cart = Get.find<Cart>(); // cart controller

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ResponsiveBuilder(
        builder: (BuildContext context, SizingInformation screen) => Column(
          children: [
            (!account.userRole.value.customer && !account.userRole.value.sales)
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
                              categories.fetchAllCategories();
                              inventory.resetInventory(fetch: true);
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
                            home.homeState(HomeState.home);
                            inventory.filterList();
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
                                home.homeState(HomeState.inventoryReport);
                                Get.back();
                              },
                            ),
                          ],
                        ),

                        // sales order
                        if (!account.userRole.value.customer &&
                            !account.userRole.value.sales)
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
                        if (!account.userRole.value.customer &&
                            !account.userRole.value.sales)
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
                        if (!account.userRole.value.customer &&
                            !account.userRole.value.sales)
                          ExpansionTile(
                            title: Text('Profit/Loss Statements'),
                            children: <Widget>[
                              ListTile(
                                title: Text('P/L Report'),
                                onTap: () {
                                  home.homeState(HomeState.analytics);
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
                (account.userRole.value.customer ||
                        account.userRole.value.sales)
                    ? IconButton(
                        icon: Icon(CupertinoIcons.person_alt),
                        onPressed: () {
                          if (account.userRole.value.customer) {
                            SharedFunctions().loginPopUp(context: context);
                          } else {
                            SharedFunctions().accountPopUp();
                          }
                        },
                      )
                    : IconButton(
                        icon: Icon(Icons.logout),
                        onPressed: () {
                          account.logout();
                          setState(() {
                            categories.fetchAllCategories();
                            inventory.initializeInventoryHiveBox();
                            cart.clearCart(home: true);
                            account.userId.value.clear();
                            account.password.value.clear();
                          });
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
