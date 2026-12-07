import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:winery_shop/models/dealer.dart';

import '../misc/constants.dart';
import '../misc/dependencies.dart';
import '../misc/enums.dart';
import '../models/category.dart';
import '../models/product.dart' as product_model;
import '../models/product.dart';

class Inventory extends GetxController {
  SB sb = SB.instance; // supabase instance
  Box<product_model.Product> productBox = Hive.box(
    products,
  ); // hive box local storage for product list
  Rx<TextEditingController> name = TextEditingController().obs,
      barcode = TextEditingController().obs,
      landingPrice = TextEditingController().obs,
      retailPrice = TextEditingController().obs,
      mrp = TextEditingController().obs,
      category = TextEditingController().obs,
      dealer = TextEditingController().obs,
      unit = TextEditingController(text: 'ml').obs,
      unitAmount = TextEditingController(text: '0.0').obs,
      bulkQty = TextEditingController(text: '1').obs,
      stock = TextEditingController(text: '0').obs;

  // int productHiveKey = -1;
  RxBool loading = true.obs, processing = false.obs;
  RxList<product_model.Product> filteredList = <product_model.Product>[].obs;
  RxList<String> units = ['ml', 'ltr', 'pcs', 'pck'].obs;
  Rx<Filter> filterBy = Filter.stockAsc.obs;
  Rx<Category?> selectedCategory = null.obs;
  Rx<Dealer?> selectedDealer = null.obs;
  Rx<TextEditingController> searchController =
      TextEditingController().obs; // search textbox controller
  Rx<String> barcodeScan = ''.obs;

  // MobileScannerController scannerController = MobileScannerController();

  @override
  onInit() {
    super.onInit();
    initializeInventoryHiveBox();
  }

  initializeInventoryHiveBox() async {
    // productBox = await Hive.openBox<product_model.Product>(products);
    await fetchAllProducts();
  }

  clearFields() {
    name.value.clear();
    landingPrice.value.clear();
    retailPrice.value.clear();
    mrp.value.clear();
    unit = TextEditingController(text: 'ml').obs;
    unitAmount = TextEditingController(text: '0.0').obs;
    bulkQty = TextEditingController(text: '1').obs;
    category.value.clear();
    dealer.value.clear();
    stock.value.clear();
  }

  // get all products
  fetchAllProducts() async {
    // 1. Instant cache load: if local cache exists, display immediately without blocking startup UI
    if (productBox.isNotEmpty) {
      filteredList.assignAll(productBox.values.toList());
      sortList();
      loading(false);
      debugPrint(
        '>> ${productBox.values.length} products loaded instantly from local cache',
      );
    } else {
      loading(true);
    }

    debugPrint('>> fetching fresh products from network');
    try {
      final val = await sb.supabase.client.from(products).select();
      final newProducts = (val as List)
          .map((e) => product_model.Product.fromJson(e))
          .toList();

      // Bulk update Hive box and update list
      await productBox.clear();
      await productBox.addAll(newProducts);

      filteredList.assignAll(productBox.values.toList());
      debugPrint('>> ${productBox.values.length} products saved to local db');
    } catch (e) {
      debugPrint('>> error getting all products: ${e.toString()}');
      if (productBox.isEmpty) {
        filteredList.clear();
      }
    } finally {
      loading(false);
      sortList();
    }
  }

  // fetch product as user's query
  Future<void> fetchProducts({bool isBarcode = false}) async {
    loading(true);
    filteredList.clear();

    try {
      if (isBarcode) {
        debugPrint('>> search (barcode) (${barcodeScan.value})');
        filteredList.addAll(
          productBox.values
              .where((p) => p.barcode.contains(barcodeScan.value))
              .toList(),
        );
        barcodeScan('');
      }
      // for dealer section
      else if (selectedDealer.value != null) {
        if (searchController.value.text.isNotEmpty) {
          debugPrint(
            '>> dealer (${selectedDealer.value!.name}) + search (${searchController.value.text})',
          );

          filteredList.addAll(
            productBox.values
                .where(
                  (p) =>
                      p.name.toString().isCaseInsensitiveContainsAny(
                        searchController.value.text,
                      ) &&
                      p.dealer == selectedDealer.value!.name,
                )
                .toList(),
          );
        } else {
          debugPrint('>> dealer (${selectedDealer.value!.name})');

          filteredList.addAll(
            productBox.values
                .where((p) => p.dealer == selectedDealer.value!.name)
                .toList(),
          );
        }
      }
      // for category section
      else if (selectedCategory.value != null) {
        if (searchController.value.text.isNotEmpty) {
          debugPrint(
            '>> category (${selectedCategory.value!.name}) + search (${searchController.value.text})',
          );

          filteredList.addAll(
            productBox.values
                .where(
                  (p) =>
                      p.category == selectedCategory.value!.name &&
                      p.name.isCaseInsensitiveContainsAny(
                        searchController.value.text,
                      ),
                )
                .toList(),
          );
        } else {
          debugPrint('>> category (${selectedCategory.value!.name})');

          filteredList.addAll(
            productBox.values
                .where((p) => p.category == selectedCategory.value!.name)
                .toList(),
          );
        }
      }
      // normal search section
      else {
        debugPrint('>> search (${searchController.value.text})');
        filteredList.addAll(
          productBox.values
              .where(
                (p) => p.name.isCaseInsensitiveContainsAny(
                  searchController.value.text,
                ),
              )
              .toList(),
        );
      }
    } catch (e) {
      debugPrint('>> error getting products: ${e.toString()}');
    } finally {
      debugPrint('>> ${filteredList.length} product found');
      sortList();
      loading(false);
    }
  }

  // apply filter for selected category for inventory report screen
  filterList({bool inventory = false}) {
    if (selectedCategory.value == null) {
      if (inventory) {
        filteredList.value = productBox.values.toList();
      } else {
        filteredList.clear();
      }
    } else {
      filteredList.value = productBox.values
          .where((e) => e.category == selectedCategory.value!.name)
          .toList();
    }

    debugPrint('>> filtered list count: ${filteredList.length}');

    sortList();
  }

  // sort product list
  sortList() {
    switch (filterBy.value) {
      case Filter.stockDesc:
        filteredList.sort((a, b) => b.stock.compareTo(a.stock));
      case Filter.mrpDesc:
        filteredList.sort((a, b) => b.mrp.compareTo(a.mrp));
      case Filter.retailDesc:
        filteredList.sort((a, b) => b.retailPrice.compareTo(a.retailPrice));

      case Filter.mrpAsc:
        filteredList.sort((a, b) => a.mrp.compareTo(b.mrp));
      case Filter.retailAsc:
        filteredList.sort((a, b) => a.retailPrice.compareTo(b.retailPrice));
      default:
        filteredList.sort((a, b) => a.stock.compareTo(b.stock));
    }

    filteredList.refresh();
  }

  // reset local filtered list
  void resetInventory({bool fetch = false}) async {
    searchController.value.clear(); // reset search controller
    if (fetch) {
      await fetchAllProducts(); // get all products
      filteredList(productBox.values.toList());
    } else {
      filteredList.clear();
    }
  }

  // add new product to inventory
  Future<bool> addNewProduct({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from(products)
          .insert(productToJson(product))
          .catchError((e) => throw e);
      debugPrint('>> product added successfully!');
      productBox.add(product); // add new product to local as wel
    } catch (e) {
      debugPrint('>> error adding product: ${e.toString()}');
      rethrow;
    } finally {
      await fetchAllProducts();

      processing(false);
    }
    return true;
  }

  // update product
  Future<bool> updateSalesProduct({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from(products)
          .update({
            'name': product.name.toString(),
            'barcode': product.barcode.toString(),
            'retail': product.retailPrice.toString(),
            'mrp': product.mrp.toString(),
            'type': product.category.toString(),
            'dealer': product.dealer.toString(),
            'stock': product.stock.toString(),
            'VAT': product.includeVat.toString(),
            'unit': product.unit.toString(),
            'amount': product.unitAmount.toString(),
            'bulk_qty': product.unitConversion.toString(),
          })
          .eq('id', product.id)
          .catchError((e) => throw e);
      debugPrint('>> updated successfully!');
      // filteredList.firstWhere((e) => e.id == product.id) = product;

      // update product locally as well
      productBox.putAt(product.key, product);
    } catch (e) {
      debugPrint('>> error updating product: ${e.toString()}');
      rethrow;
    } finally {
      // await fetchAllProducts();
      await fetchProducts();
      processing(false);
    }
    return true;
  }
}
