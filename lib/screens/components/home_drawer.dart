import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:universal_platform/universal_platform.dart';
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
  Inventory inventory = Get.find<Inventory>(); // inventory controller
  Categories categories = Get.find<Categories>(); // categories controller
  Cart cart = Get.find<Cart>(); // cart controller

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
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
              icon: Icon(Icons.refresh),
            ),
            title: Text(
              sb.auth.currentUser!.email
                  .toString()
                  .replaceAll('@winery.com', '')
                  .capitalizeFirst!,
            ),
          ),

          // inventory
          Divider(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Inventory',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.inventory_2_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
          ListTile(
            title: Text('Inventory'),
            trailing: Icon(Icons.edit),
            onTap: () => Get.to(
              () => screen_inventory.Inventory(),
            )!.whenComplete(() => inventory.resetInventory()),
          ),
          ListTile(
            title: Text('Inventory Report'),
            // trailing: Icon(Icons.line_axis_sharp),
            onTap: () => Get.to(
              () => InventoryReport(),
            )!.whenComplete(() => inventory.resetInventory()),
          ),

          // customer loyalty
          Divider(),
          ListTile(
            title: Text('Customer Loyalty'),
            trailing: Icon(Icons.people),
            onTap: () => Get.to(() => LoyaltyManagement()),
          ),

          // purchase order
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Purchase Orders',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.water_drop_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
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

          // sales order
          Divider(),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sales Orders',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.water_drop_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
          ListTile(
            title: Text('Sales Order Report'),
            // trailing: Icon(Icons.water_drop_outlined),
            onTap: () => Get.to(() => SalesOrderReport()),
          ),
          ListTile(
            title: Text('Credit Sales Order Report'),
            // trailing: Icon(Icons.water_drop_outlined),
            onTap: () => Get.to(() => SalesOrderReport(isCredit: true)),
          ),

          // pods
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PODs',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.cloud_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
          ListTile(
            title: Text('Sales Order Report'),
            // trailing: Icon(Icons.cloud_queue),
            onTap: () => Get.to(() => SalesOrderReport(isPods: true)),
          ),
          if (UniversalPlatform.isDesktopOrWeb)
            ListTile(
              title: Text('Purchase Order'),
              trailing: Icon(Icons.add),
              onTap: () => Get.to(() => PurchaseOrder(isPods: true)),
            ),
          ListTile(
            title: Text('Purchase Order Report'),
            // trailing: Icon(Icons.cloud_queue),
            onTap: () => Get.to(() => PurchaseOrderReport(isPods: true)),
          ),

          // snacks
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Snacks',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.food_bank_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
          ListTile(
            title: Text('Sales Order Report'),
            // trailing: Icon(Icons.fastfood),
            onTap: () => Get.to(() => SalesOrderReport(isSnacks: true)),
          ),
          if (UniversalPlatform.isDesktopOrWeb)
            ListTile(
              title: Text('Purchase Order'),
              trailing: Icon(Icons.add),
              onTap: () => Get.to(() => PurchaseOrder(isSnacks: true)),
            ),
          ListTile(
            title: Text('Purchase Order Report'),
            // trailing: Icon(Icons.fastfood),
            onTap: () => Get.to(() => PurchaseOrderReport(isSnacks: true)),
          ),

          // dealer
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dealer',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.factory_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
          ListTile(
            title: Text('Dealers'),
            // trailing: Icon(Icons.factory_outlined),
            onTap: () => Get.to(() => Dealer()),
          ),

          // saving
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Savings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.savings_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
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

          // expenses
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Expenses',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.monetization_on_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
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

          // assets
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Assets',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.cases_outlined),
              ],
            ),
          ),
          Divider(indent: 20, endIndent: 20),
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

          // debit note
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
          Divider(),
          Text(
            'Profit/Loss',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Divider(indent: 20, endIndent: 20),
          ListTile(
            title: Text('P/L Report'),
            onTap: () => Get.to(() => ProfitLossReport()),
          ),
          ListTile(
            title: Text('P/L Report (PODs)'),
            onTap: () => Get.to(() => ProfitLossReport(isPods: true)),
          ),
          Divider(),

          ListTile(
            title: Text('Logout'),
            onTap: () {
              SB.instance.supabase.client.auth.signOut();
              Get.offAll(() => Login());
            },
            trailing: Icon(Icons.logout),
          ),
        ],
      ),
    );
  }
}
