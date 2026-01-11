import 'package:animations/animations.dart';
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
    return OpenContainer(
      transitionDuration: Duration(milliseconds: 800),
      closedElevation: 4,
      closedBuilder: (BuildContext context, void Function() action) => SizedBox(
        height: 75,
        width: 150,
        child: Center(
          child: Text(
            widget.category.name.capitalizeFirst!,
            // style: TextStyle(fontSize: 24),
            textScaler: TextScaler.linear(1.2),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      onClosed: (val) {
        inventory.searchController.value.clear();
        inventory.filteredList.clear();
      },
      openBuilder:
          (BuildContext context, void Function({Object? returnValue}) action) {
            inventory.selectedCategory = widget.category.obs;

            // inventory.searchController.value.clear();
            // inventory.fetchProducts();

            return ProductList(productQuery: widget.category.name);
          },
    );
  }
}
