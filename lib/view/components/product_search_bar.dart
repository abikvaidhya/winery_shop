import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/view/components/barcode_scanner_page.dart';

import '../../controllers/account.dart';
import '../../controllers/inventory.dart';

class ProductSearchBar extends StatefulWidget {
  const ProductSearchBar({super.key});

  @override
  State<ProductSearchBar> createState() => _ProductSearchBarState();
}

class _ProductSearchBarState extends State<ProductSearchBar> {
  // search key
  final searchKey = GlobalKey<FormState>();

  // inventory controller
  final Inventory inventoryController = Get.find<Inventory>();

  // account controller
  final Account accountController = Get.find<Account>();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          // search bar
          Expanded(
            child: Form(
              key: searchKey,
              child: TextFormField(
                controller: inventoryController.searchController.value,
                decoration: InputDecoration(
                  maintainHintSize: false,
                  labelText: 'Search',
                  labelStyle: TextStyle(fontStyle: FontStyle.italic),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search),
                  suffix: IconButton(
                    onPressed: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      inventoryController.resetInventory();
                    },
                    icon: Icon(Icons.clear),
                  ),
                ),
                onFieldSubmitted: (v) {
                  if (v.trim().isNotEmpty) {
                    inventoryController.fetchProducts();
                  } else {
                    inventoryController.resetInventory();
                  }
                },
                onTap: inventoryController.resetInventory,
                onTapOutside: (v) {
                  if (inventoryController.searchController.value.text
                      .trim()
                      .isNotEmpty) {
                    inventoryController.fetchProducts();
                  } else {
                    inventoryController.resetInventory();
                  }
                },
              ),
            ),
          ),

          // barcode scanner
          if (accountController.isMobile.value)
            IconButton(
              onPressed: () {
                Get.to(() => BarcodeScannerPage())!.whenComplete(() {
                  if (inventoryController.barcodeScan.value.isNotEmpty) {
                    inventoryController.fetchProducts(isBarcode: true);
                  }
                });
              },
              icon: Icon(CupertinoIcons.barcode),
            ),
        ],
      ),
    );
  }
}
