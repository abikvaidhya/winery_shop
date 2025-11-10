import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/sales_order.dart';
import '../misc/enums.dart';
import '../screens/components/products_tile.dart';
import '../controllers/product.dart';
import '../controllers/cart.dart' as controller_cart;

class ProductList extends StatefulWidget {
  const ProductList({super.key, required this.productQuery});

  final String productQuery;

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  final searchKey = GlobalKey<FormState>();
  Product productController = Get.find<Product>();
  controller_cart.Cart cartController = Get.find<controller_cart.Cart>();

  @override
  void dispose() {
    productController.searchController.value.clear();
    productController.filteredProducts.clear();
    super.dispose();
  }

  _showSortSheet() {
    Get.bottomSheet(
      backgroundColor: Colors.white,
      SizedBox(
        height: 300,
        child: Column(
          spacing: 10,
          children: [
            SizedBox.shrink(),
            Text('Sort by', style: TextStyle(fontSize: 18)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 15),
                children: [
                  Obx(
                    () => ListTile(
                      onTap: () {
                        productController.filterBy(Filter.mrpAsc);
                        productController.sortProducts();
                        Get.back();
                      },
                      leading: Icon(
                        (productController.filterBy.value != Filter.mrpAsc)
                            ? Icons.check_box_outline_blank
                            : Icons.check_box,
                      ),
                      title: Text('MRP ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        productController.filterBy(Filter.mrpDesc);
                        productController.sortProducts();
                        Get.back();
                      },
                      leading: Icon(
                        (productController.filterBy.value != Filter.mrpDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('MRP descendant'),
                      trailing: Icon(Icons.arrow_upward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        productController.filterBy(Filter.retailAsc);
                        productController.sortProducts();
                        Get.back();
                      },
                      leading: Icon(
                        (productController.filterBy.value != Filter.retailAsc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Retail ascendant'),
                      trailing: Icon(Icons.arrow_downward),
                    ),
                  ),
                  Obx(
                    () => ListTile(
                      onTap: () {
                        productController.filterBy(Filter.retailDesc);
                        productController.sortProducts();
                        Get.back();
                      },
                      leading: Icon(
                        (productController.filterBy.value != Filter.retailDesc)
                            ? Icons.check_box_outline_blank
                            : (Icons.check_box),
                      ),
                      title: Text('Retail descendant'),
                      trailing: Icon(Icons.arrow_upward),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productQuery),
        actions: [
          Obx(() => Text('Cart Total: ${cartController.cart.value.netTotal}')),
          SizedBox(width: 15),
          IconButton(
            onPressed: () => Get.off(() => SalesOrder()),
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
                  // search box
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

                  IconButton(
                    onPressed: _showSortSheet,
                    icon: Icon(Icons.filter_list_rounded),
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
