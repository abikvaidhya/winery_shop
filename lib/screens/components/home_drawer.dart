import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:universal_platform/universal_platform.dart';
import 'package:winery_shop/controllers/account.dart';
import '../../controllers/cart.dart';
import '../../controllers/categories.dart';
import '../../controllers/inventory.dart';
import '../../misc/dependencies.dart';
import '../assets.dart';
import '../assets_report.dart';
import '../dealer.dart';
import '../expense.dart';
import '../expense_report.dart';
import '../inventory_report.dart';
import '../inventory.dart' as screen_inventory;
import '../login.dart';
import '../loyalty_management.dart';
import '../profit_loss_report.dart';
import '../purchase_order.dart';
import '../purchase_order_report.dart';
import '../sales_order_report.dart';
import '../saving.dart';
import 'qr.dart';

class HomeDrawer extends StatefulWidget {
  const HomeDrawer({super.key});

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  final sb = SB.instance.supabase.client; // supabase instance
  Account account = Get.find<Account>(); // account controller
  Inventory inventory = Get.find<Inventory>(); // inventory controller
  Categories categories = Get.find<Categories>(); // categories controller
  Cart cart = Get.find<Cart>(); // cart controller

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!account.userRole.value.customer && !account.userRole.value.sales)
          Expanded(
            child: ListView(
              shrinkWrap: true,
              children: [
                SizedBox(height: 10),
                ListTile(
                  leading: IconButton(
                    onPressed: () {
                      Qr().showQR();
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

                // inventory
                ExpansionTile(
                  title: Text('Inventory'),
                  // subtitle: Text('View/Update inventory'),
                  children: <Widget>[
                    if (!account.userRole.value.customer &&
                        !account.userRole.value.sales)
                      ListTile(
                        title: Text('Inventory'),
                        trailing: Icon(Icons.edit),
                        onTap: () => Get.to(
                          () => screen_inventory.Inventory(),
                        )!.whenComplete(() => inventory.resetInventory()),
                      ),
                    if (!account.userRole.value.customer)
                      ListTile(
                        title: Text('Inventory Report'),
                        // trailing: Icon(Icons.line_axis_sharp),
                        onTap: () => Get.to(
                          () => InventoryReport(),
                        )!.whenComplete(() => inventory.resetInventory()),
                      ),
                  ],
                ),

                // purchase order
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('Purchase Orders'),
                    // subtitle: Text('Update Purchase orders'),
                    children: <Widget>[
                      if (UniversalPlatform.isDesktopOrWeb)
                        ListTile(
                          title: Text('Purchase Order'),
                          trailing: Icon(Icons.add),
                          onTap: () => Get.to(() => PurchaseOrder()),
                        ),
                      ListTile(
                        title: Text('Purchase Order Report'),
                        // trailing: Icon(Icons.line_axis_sharp),
                        onTap: () => Get.to(() => PurchaseOrderReport()),
                      ),
                    ],
                  ),

                // sales order
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('Sales Orders'),
                    // subtitle: Text('View/Update sales orders'),
                    children: <Widget>[
                      ListTile(
                        title: Text('Sales Order Report'),
                        // trailing: Icon(Icons.water_drop_outlined),
                        onTap: () => Get.to(() => SalesOrderReport()),
                      ),
                      ListTile(
                        title: Text('Credit Sales Order Report'),
                        // trailing: Icon(Icons.water_drop_outlined),
                        onTap: () =>
                            Get.to(() => SalesOrderReport(isCredit: true)),
                      ),
                    ],
                  ),

                // pods
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('PODs'),
                    // subtitle: Text('Sales/Purchase orders for PODs'),
                    children: <Widget>[
                      ListTile(
                        title: Text('Sales Order Report'),
                        // trailing: Icon(Icons.cloud_queue),
                        onTap: () =>
                            Get.to(() => SalesOrderReport(isPods: true)),
                      ),
                      if (UniversalPlatform.isDesktopOrWeb)
                        ListTile(
                          title: Text('Purchase Order'),
                          trailing: Icon(Icons.add),
                          onTap: () =>
                              Get.to(() => PurchaseOrder(isPods: true)),
                        ),
                      ListTile(
                        title: Text('Purchase Order Report'),
                        // trailing: Icon(Icons.cloud_queue),
                        onTap: () =>
                            Get.to(() => PurchaseOrderReport(isPods: true)),
                      ),
                    ],
                  ),

                // snacks
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('Snacks'),
                    // subtitle: Text('Sales/Purchase orders for snacks'),
                    children: <Widget>[
                      ListTile(
                        title: Text('Sales Order Report'),
                        // trailing: Icon(Icons.fastfood),
                        onTap: () =>
                            Get.to(() => SalesOrderReport(isSnacks: true)),
                      ),
                      if (UniversalPlatform.isDesktopOrWeb)
                        ListTile(
                          title: Text('Purchase Order'),
                          trailing: Icon(Icons.add),
                          onTap: () =>
                              Get.to(() => PurchaseOrder(isSnacks: true)),
                        ),
                      ListTile(
                        title: Text('Purchase Order Report'),
                        // trailing: Icon(Icons.fastfood),
                        onTap: () =>
                            Get.to(() => PurchaseOrderReport(isSnacks: true)),
                      ),
                    ],
                  ),

                // dealer
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('Dealer'),
                    // subtitle: Text('View dealers'),
                    children: <Widget>[
                      ListTile(
                        title: Text('Dealers'),
                        // trailing: Icon(Icons.factory_outlined),
                        onTap: () => Get.to(() => Dealer()),
                      ),
                    ],
                  ),

                // saving
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('Savings'),
                    // subtitle: Text('Add savings'),
                    children: <Widget>[
                      ListTile(
                        title: Text('Savings'),
                        trailing: Icon(Icons.add),
                        onTap: () => Get.to(() => Saving()),
                      ),
                      // ListTile(
                      //   title: Text('Savings Report'),
                      //   trailing: Icon(Icons.auto_graph),
                      //   onTap: () => Get.to(() => Saving()),
                      // ),
                    ],
                  ),

                // expenses
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('Expenses'),
                    // subtitle: Text('View/Update expenses'),
                    children: <Widget>[
                      if (UniversalPlatform.isDesktopOrWeb)
                        ListTile(
                          title: Text('Expense'),
                          trailing: Icon(Icons.add),
                          onTap: () => Get.to(() => Expense()),
                        ),
                      ListTile(
                        title: Text('Expense Report'),
                        onTap: () => Get.to(() => ExpensesReport()),
                      ),
                    ],
                  ),

                // assets
                if (account.userRole.value.admin)
                  ExpansionTile(
                    title: Text('Assets'),
                    // subtitle: Text('View/Update assets'),
                    children: <Widget>[
                      if (UniversalPlatform.isDesktopOrWeb)
                        ListTile(
                          title: Text('Current Assets'),
                          trailing: Icon(Icons.add),
                          onTap: () => Get.to(() => Assets(isFixed: false)),
                        ),
                      ListTile(
                        title: Text('Current Assets Report'),
                        // trailing: Icon(Icons.line_axis_sharp),
                        onTap: () => Get.to(() => AssetsReport(isFixed: false)),
                      ),
                      if (UniversalPlatform.isDesktopOrWeb)
                        ListTile(
                          title: Text('Fixed Assets'),
                          trailing: Icon(Icons.add),
                          onTap: () => Get.to(() => Assets(isFixed: true)),
                        ),
                      ListTile(
                        title: Text('Fixed Assets Report'),
                        // trailing: Icon(Icons.line_axis_sharp),
                        onTap: () => Get.to(() => AssetsReport(isFixed: true)),
                      ),
                    ],
                  ),

                // debit note
                // if (account.userRole.value.admin)
                // Divider(indent: 20, endIndent: 20),
                // if (UniversalPlatform.isDesktopOrWeb)
                //   ListTile(
                //     title: Text('Debit Note'),
                //     trailing: Icon(Icons.add),
                //     onTap: () => Get.to(() => Expense()),
                //   ),
                // if (UniversalPlatform.isWeb || UniversalPlatform.isDesktopOrWeb)
                //   ListTile(
                //     title: Text('Debit Note History'),
                //     trailing: Icon(Icons.assignment_return),
                //     onTap: () => Get.to(() => Expense()),
                //   ),

                // profit loss
                if (!account.userRole.value.customer &&
                    !account.userRole.value.sales)
                  ExpansionTile(
                    title: Text('Profit/Loss Statements'),
                    // subtitle: Text('View/Update PL reports'),
                    children: <Widget>[
                      ListTile(
                        title: Text('P/L Report'),
                        onTap: () => Get.to(() => ProfitLossReport()),
                      ),
                      ListTile(
                        title: Text('P/L Report (PODs)'),
                        onTap: () =>
                            Get.to(() => ProfitLossReport(isPods: true)),
                      ),
                    ],
                  ),

                // lamachour section
                if (account.userRole.value.admin ||
                    account.userRole.value.staff)
                  ExpansionTile(
                    title: Text('Lamachour Section'),
                    // subtitle: Text('View/Update sales orders'),
                    children: <Widget>[
                      if (UniversalPlatform.isDesktopOrWeb)
                        ListTile(
                          title: Text('Purchase Order'),
                          trailing: Icon(Icons.add),
                          onTap: () =>
                              Get.to(() => PurchaseOrder(isLamachour: true)),
                        ),
                      ListTile(
                        title: Text('Purchase Order Report'),
                        // trailing: Icon(Icons.fastfood),
                        onTap: () => Get.to(
                          () => PurchaseOrderReport(isLamachour: true),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

        ListTile(
          leading: (account.userRole.value.admin)
              ? IconButton(
                  onPressed: () => Get.to(() => LoyaltyManagement()),
                  icon: Icon(Icons.people),
                )
              : null,
          trailing: IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              SB.instance.supabase.client.auth.signOut();
              Get.offAll(() => Login());
            },
          ),
        ),
      ],
    );
  }
}
