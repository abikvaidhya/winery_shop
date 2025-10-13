import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/product.dart';
import '../category.dart';

class CategoryTile extends StatefulWidget {
  const CategoryTile({super.key, required this.category});

  final String category;

  @override
  State<CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<CategoryTile> {
  Product productController = Get.find<Product>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        productController.searchController.value.clear();
        productController.fetchProduct(category: widget.category);
        Get.to(() => Category(category: widget.category));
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
            widget.category.capitalizeFirst!,
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
