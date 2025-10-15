import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../screens/components/products_tile.dart';
import '../controllers/product.dart';
import '../controllers/cart.dart' as controller_cart;
import 'cart.dart';

class Category extends StatefulWidget {
  const Category({super.key, required this.category});

  final String category;

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  final searchKey = GlobalKey<FormState>();
  Product productController = Get.find<Product>();
  controller_cart.Cart cartController = Get.find<controller_cart.Cart>();

  @override
  void dispose() {
    productController.searchController.value.clear();
    productController.filteredProducts.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: [
          Obx(()=> Text('Cart Total: ${cartController.cart.value.netTotal}')),
          SizedBox(width: 15),
          IconButton(
            onPressed: () => Get.off(() => Cart()),
            icon: Icon(Icons.shopping_cart, size: 35),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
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
                                productController.filteredProducts(
                                  productController.products,
                                );
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          onChanged: (value) {
                            if (value.trim().isNotEmpty) {
                              productController.filteredProducts(
                                productController.products
                                    .where(
                                      (e) => e.name.toLowerCase().contains(
                                        value.trim().toLowerCase(),
                                      ),
                                    )
                                    .toList(),
                              );
                            } else {
                              productController.filteredProducts(
                                productController.products,
                              );
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Obx(
                () => productController.loadingProducts.value
                    ? Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: productController.filteredProducts.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return ProductsTile(
                            product: productController.filteredProducts[index],
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return SizedBox(height: 20);
                        },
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
