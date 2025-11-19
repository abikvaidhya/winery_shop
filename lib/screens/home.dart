import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:universal_platform/universal_platform.dart';
import 'package:winery_shop/screens/assets.dart';
import 'package:winery_shop/screens/assets_report.dart';
import 'package:winery_shop/screens/components/qr.dart';
import 'package:winery_shop/screens/loyalty_management.dart';
import 'package:winery_shop/screens/dealer.dart';
import 'package:winery_shop/screens/sales_order.dart';
import 'package:winery_shop/screens/saving.dart';
import 'profit_loss_report.dart';
import '../screens/purchase_order_report.dart';
import '../controllers/categories.dart';
import '../controllers/inventory.dart' as controller_inventory;
import '../screens/expense.dart';
import '../screens/expense_report.dart';
import '../screens/sales_order_report.dart';
import '../models/category.dart';
import '../screens/components/category_tile.dart';
import '../screens/components/products_tile.dart';
import '../screens/purchase_order.dart';
import '../screens/inventory.dart';
import '../screens/inventory_report.dart';
import '../controllers/cart.dart';
import '../misc/dependencies.dart';
import 'login.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final searchKey = GlobalKey<FormState>();
  final sb = SB.instance.supabase.client; // supabase instance
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );
  Categories categoriesController = Get.put(Categories(), permanent: true);
  Cart cartController = Get.put(Cart(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Obx(
        () => (cartController.cart.value.products.isNotEmpty)
            ? IconButton(
                onPressed: () => Get.to(() => SalesOrder()),
                icon: Icon(Icons.shopping_cart, size: 35),
              )
            : SizedBox.shrink(),
      ),
      appBar: AppBar(
        title: Text('Winery POS'),
        centerTitle: true,
        actions: [
          Obx(
            () => (cartController.cart.value.products.isNotEmpty)
                ? Text('Cart Total: ${cartController.cart.value.netTotal}')
                : SizedBox.shrink(),
          ),
          SizedBox(width: 15),
        ],
      ),
      drawer: SafeArea(
        child: Drawer(
          child: SingleChildScrollView(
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
                      categoriesController.fetchAllCategories();
                      inventory.fetchAllProducts();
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

                Divider(),
                Text('Inventory'),
                Divider(indent: 20, endIndent: 20),
                ListTile(
                  title: Text('Inventory'),
                  trailing: Icon(Icons.edit),
                  onTap: () => Get.to(() => Inventory()),
                ),
                ListTile(
                  title: Text('Inventory Report'),
                  trailing: Icon(Icons.line_axis_sharp),
                  onTap: () => Get.to(() => InventoryReport()),
                ),
                ListTile(
                  title: Text('Customer Loyalty'),
                  trailing: Icon(Icons.people),
                  onTap: () => Get.to(() => LoyaltyManagement()),
                ),

                Divider(),
                Text('Purchase Orders'),
                Divider(indent: 20, endIndent: 20),
                if (UniversalPlatform.isDesktopOrWeb)
                  ListTile(
                    title: Text('Purchase Order'),
                    trailing: Icon(Icons.add),
                    onTap: () => Get.to(() => PurchaseOrder()),
                  ),
                ListTile(
                  title: Text('Purchase Order Report'),
                  trailing: Icon(Icons.line_axis_sharp),
                  onTap: () => Get.to(() => PurchaseOrderReport()),
                ),

                Divider(),
                Text('Sales Orders'),
                Divider(indent: 20, endIndent: 20),
                ListTile(
                  title: Text('Sales Order Report'),
                  trailing: Icon(Icons.point_of_sale_sharp),
                  onTap: () => Get.to(() => SalesOrderReport()),
                ),
                ListTile(
                  title: Text('Credit Sales Order Report'),
                  trailing: Icon(Icons.point_of_sale_sharp),
                  onTap: () => Get.to(() => SalesOrderReport(isCredit: true)),
                ),

                Divider(),
                Text('PODs'),
                Divider(indent: 20, endIndent: 20),
                ListTile(
                  title: Text('Sales Order Report'),
                  trailing: Icon(Icons.auto_graph),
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
                  trailing: Icon(Icons.auto_graph),
                  onTap: () => Get.to(() => PurchaseOrderReport(isPods: true)),
                ),

                Divider(),
                Text('Snacks'),
                Divider(indent: 20, endIndent: 20),

                ListTile(
                  title: Text('Sales Order Report'),
                  trailing: Icon(Icons.auto_graph),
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
                  trailing: Icon(Icons.auto_graph),
                  onTap: () =>
                      Get.to(() => PurchaseOrderReport(isSnacks: true)),
                ),

                Divider(),
                Text('Dealer'),
                Divider(indent: 20, endIndent: 20),

                ListTile(
                  title: Text('Dealers'),
                  trailing: Icon(Icons.factory_outlined),
                  onTap: () => Get.to(() => Dealer()),
                ),

                Divider(),
                Text('Expenses'),
                Divider(indent: 20, endIndent: 20),

                if (UniversalPlatform.isDesktopOrWeb)
                  ListTile(
                    title: Text('Expense'),
                    trailing: Icon(Icons.add),
                    onTap: () => Get.to(() => Expense()),
                  ),
                ListTile(
                  title: Text('Expense Report'),
                  trailing: Icon(Icons.line_axis_sharp),
                  onTap: () => Get.to(() => ExpensesReport()),
                ),

                Divider(),
                Text('Assets'),
                Divider(indent: 20, endIndent: 20),
                if (UniversalPlatform.isDesktopOrWeb)
                  ListTile(
                    title: Text('Current Assets'),
                    trailing: Icon(Icons.add),
                    onTap: () => Get.to(() => Assets(isFixed: false)),
                  ),
                ListTile(
                  title: Text('Current Assets Report'),
                  trailing: Icon(Icons.line_axis_sharp),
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
                  trailing: Icon(Icons.line_axis_sharp),
                  onTap: () => Get.to(() => AssetsReport(isFixed: true)),
                ),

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
                Divider(),
                Text('Savings'),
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
                Divider(),
                Text('Profit/Loss'),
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
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 20,
            children: [
              // search bar
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.brown),
                      ),
                      child: Form(
                        key: searchKey,
                        child: TextFormField(
                          controller: inventory.searchController.value,
                          decoration: InputDecoration(
                            hintText: 'Item name',
                            labelText: 'Search',
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                            suffix: IconButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                inventory.searchController.value
                                    .clear();
                                inventory.filteredList.clear();
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onChanged: (v) {
                            if (v.trim().isNotEmpty) {
                              inventory.fetchProducts();
                            } else {
                              inventory.filteredList.clear();
                            }
                          },
                          // onFieldSubmitted: (value) {
                          //   if (value.trim().isNotEmpty) {
                          //     productController.fetchProduct();
                          //   } else {
                          //     productController.products.clear();
                          //   }
                          // },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Obx(
                () =>
                    inventory.loading.value ||
                        categoriesController.loadingCategories.value
                    ? Center(child: CircularProgressIndicator())
                    : inventory.searchController.value.text.isNotEmpty
                    ? ListView.separated(
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: inventory.filteredList.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return ProductsTile(
                            product: inventory.filteredList[index],
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return SizedBox(height: 20);
                        },
                      )
                    : Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (Category i in categoriesController.categories)
                            CategoryTile(category: i.name),
                        ],
                      ),
              ),

              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
