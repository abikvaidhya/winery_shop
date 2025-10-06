import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/categories.dart';
import 'package:winery_shop/controllers/product.dart';
import 'package:winery_shop/screens/sales_order.dart';
import 'package:winery_shop/models/category.dart';
import 'package:winery_shop/screens/components/category_tile.dart';
import 'package:winery_shop/screens/components/products_tile.dart';
import 'package:winery_shop/screens/expenses.dart';
import 'package:winery_shop/screens/inventory.dart';
import 'package:winery_shop/screens/inventory_report.dart';
import '../controllers/cart.dart';
import '../misc/dependencies.dart';
import '../screens/cart.dart' as cart_screen;
import 'login.dart';

class Home extends StatelessWidget {
  Home({super.key});

  final searchKey = GlobalKey<FormState>();
  Product productController = Get.put(Product(), permanent: true);
  Categories categoriesController = Get.put(Categories(), permanent: true);
  Cart cartController = Get.put(Cart(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: ElevatedButton(
        child: Icon(Icons.shopping_cart),
        onPressed: () => Get.to(() => cart_screen.Cart()),
      ),
      appBar: AppBar(title: Text('Winery POS'), centerTitle: true),
      drawer: SafeArea(
        child: Drawer(
          child: Column(
            spacing: 10,
            children: [
              SizedBox(height: 20),
              ListTile(
                title: Text('Sales Orders'),
                onTap: () => Get.to(() => SalesOrder()),
              ),
              ListTile(
                title: Text('Inventory'),
                onTap: () => Get.to(() => Inventory()),
              ),
              ListTile(
                title: Text('Inventory Report'),
                onTap: () => Get.to(() => InventoryReport()),
              ),
              ListTile(
                title: Text('Expenses'),
                onTap: () => Get.to(() => Expense()),
              ),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () {
                      SB.instance.supabase.client.auth.signOut();
                      Get.offAll(() => Login());
                    },
                    icon: Icon(Icons.logout),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 20,
            children: [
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
                          controller: productController.searchController.value,
                          decoration: InputDecoration(
                            hintText: 'Item name',
                            labelText: 'Search',
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                            suffix: IconButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                productController.searchController.value
                                    .clear();
                                productController.products.clear();
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onFieldSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              productController.fetchProduct();
                            } else {
                              productController.products.clear();
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Obx(
                () =>
                    productController.loadingProducts.value ||
                        categoriesController.loadingCategories.value
                    ? Center(child: CircularProgressIndicator())
                    : productController.searchController.value.text.isNotEmpty
                    ? ListView.separated(
                        itemCount: productController.products.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return ProductsTile(
                            product: productController.products[index],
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
