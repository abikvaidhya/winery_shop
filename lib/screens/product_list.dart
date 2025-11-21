import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/inventory.dart';
import 'package:winery_shop/screens/sales_order.dart';
import '../misc/enums.dart';
import '../screens/components/products_tile.dart';
import '../controllers/cart.dart' as controller_cart;

class ProductList extends StatefulWidget {
  const ProductList({super.key, required this.productQuery});

  final String productQuery;

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  final searchKey = GlobalKey<FormState>();
  Inventory product = Get.find<Inventory>();
  controller_cart.Cart cart = Get.find<controller_cart.Cart>();

  @override
  void dispose() {
    product.searchController.value.clear();
    product.filteredList.clear();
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
                        product.filterBy(Filter.mrpAsc);
                        product.sortList();
                        Get.back();
                      },
                      leading: Icon(
                        (product.filterBy.value != Filter.mrpAsc)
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
                        product.filterBy(Filter.mrpDesc);
                        product.sortList();
                        Get.back();
                      },
                      leading: Icon(
                        (product.filterBy.value != Filter.mrpDesc)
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
                        product.filterBy(Filter.retailAsc);
                        product.sortList();
                        Get.back();
                      },
                      leading: Icon(
                        (product.filterBy.value != Filter.retailAsc)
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
                        product.filterBy(Filter.retailDesc);
                        product.sortList();
                        Get.back();
                      },
                      leading: Icon(
                        (product.filterBy.value != Filter.retailDesc)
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
          Obx(() => Text('Cart Total: ${cart.cart.value.netTotal}')),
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
                          controller: product.searchController.value,
                          decoration: InputDecoration(
                            hintText: 'Item name',
                            labelText: 'Search',
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                            suffix: IconButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                product.searchController.value.clear();
                                product.fetchProducts(
                                  query: widget.productQuery,
                                );
                              },
                              icon: Icon(Icons.clear),
                            ),
                          ),
                          // onFieldSubmitted: (value){},
                          onChanged: (value) {
                            if (value.trim().isNotEmpty) {
                              product.filteredList(
                                product.allProducts
                                    .where(
                                      (e) =>
                                          e.name.toLowerCase().contains(
                                            value.trim().toLowerCase(),
                                          ) &&
                                          e.category.contains(
                                            widget.productQuery,
                                          ),
                                    )
                                    .toList(),
                              );
                            } else {
                              product.fetchProducts(query: widget.productQuery);
                            }
                          },
                          onFieldSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              product.filteredList(
                                product.allProducts
                                    .where(
                                      (e) =>
                                          e.name.toLowerCase().contains(
                                            value.trim().toLowerCase(),
                                          ) &&
                                          e.category.contains(
                                            widget.productQuery,
                                          ),
                                    )
                                    .toList(),
                              );
                            } else {
                              product.fetchProducts(query: widget.productQuery);
                            }
                          },
                          onTapOutside: (value) {
                            if (product.searchController.value.text
                                .trim()
                                .isNotEmpty) {
                              product.filteredList(
                                product.allProducts
                                    .where(
                                      (e) =>
                                          e.name.toLowerCase().contains(
                                            product.searchController.value.text
                                                .trim()
                                                .toLowerCase(),
                                          ) &&
                                          e.category.contains(
                                            widget.productQuery,
                                          ),
                                    )
                                    .toList(),
                              );
                            } else {
                              product.fetchProducts(query: widget.productQuery);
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
                () => product.loading.value
                    ? Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: product.filteredList.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return ProductsTile(
                            product: product.filteredList[index],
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
