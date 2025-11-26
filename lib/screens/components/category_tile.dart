import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/inventory.dart';
import 'package:winery_shop/models/category.dart';
import '../product_list.dart';

class CategoryTile extends StatefulWidget {
  const CategoryTile({super.key, required this.category});

  final Category category;

  @override
  State<CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<CategoryTile> {
  Inventory inventory = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        inventory.searchController.value.clear();
        inventory.selectedCategory = widget.category.obs;
        inventory.fetchProducts();

        Get.to(
          () => ProductList(productQuery: widget.category.name),
        )!.whenComplete(() => inventory.selectedCategory = null.obs);
      },
      child: Container(
        height: 150,
        width: 150,
        margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        padding: EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.brown.shade100,
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        child: Center(
          child: Text(
            widget.category.name.capitalizeFirst!,
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
