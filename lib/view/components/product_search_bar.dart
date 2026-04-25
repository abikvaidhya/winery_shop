import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/inventory.dart';

class ProductSearchBar extends StatefulWidget {
  const ProductSearchBar({super.key});

  @override
  State<ProductSearchBar> createState() => _ProductSearchBarState();
}

class _ProductSearchBarState extends State<ProductSearchBar> {
  final searchKey = GlobalKey<FormState>();

  Inventory inventory = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Form(
        key: searchKey,
        child: TextFormField(
          controller: inventory.searchController.value,
          decoration: InputDecoration(
            maintainHintSize: false,
            labelText: 'Search',
            labelStyle: TextStyle(fontStyle: FontStyle.italic),
            contentPadding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search),
            suffix: IconButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                inventory.resetInventory();
              },
              icon: Icon(Icons.clear),
            ),
          ),
          onFieldSubmitted: (v) {
            if (v.trim().isNotEmpty) {
              inventory.fetchProducts();
            } else {
              inventory.resetInventory();
            }
          },
          onTap: inventory.resetInventory,
          onTapOutside: (v) {
            if (inventory.searchController.value.text.trim().isNotEmpty) {
              inventory.fetchProducts();
            } else {
              inventory.resetInventory();
            }
          },
        ),
      ),
    );
  }
}
