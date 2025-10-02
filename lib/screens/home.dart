import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/categories.dart';
import 'package:winery_shop/controllers/product.dart';
import 'package:winery_shop/controllers/login.dart' as login_controller;
import 'package:winery_shop/models/category.dart';
import 'package:winery_shop/screens/components/category_tile.dart';
import 'package:winery_shop/screens/components/products_tile.dart';
import '../controllers/cart.dart';
import '../misc/dependencies.dart';
import '../screens/cart.dart' as cart_screen;
import 'login.dart';

class Home extends StatelessWidget {
  Home({super.key});

  // login_controller.Login loginController = Get.find<login_controller.Login>();

  final searchKey = GlobalKey<FormState>();

  Product productController = Get.put(Product(), permanent: true);

  Categories categoriesController = Get.put(Categories(), permanent: true);

  Cart cartController = Get.put(Cart(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Winery POS'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              SB.instance.supabase.client.auth.signOut();
              Get.offAll(() => Login());
            },
          ),
        ],
      ),
      drawer: SafeArea(
        child: Drawer(
          child: Column(
            spacing: 10,
            children: [
              SizedBox(height: 20),
              ListTile(
                title: Text('Cart'),
                onTap: () => Get.to(() => cart_screen.Cart()),
              ),
              ListTile(title: Text('Inventory')),
              ListTile(title: Text('Orders')),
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
                    productController.searchController.value.text.isNotEmpty &&
                        !productController.loadingProducts.value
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
                    : productController.searchController.value.text.isEmpty &&
                          categoriesController.categories.isNotEmpty &&
                          !categoriesController.loadingCategories.value
                    ? Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (Category i in categoriesController.categories)
                            CategoryTile(category: i.name),
                        ],
                      )
                    : Center(child: CircularProgressIndicator()),
              ),

              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
