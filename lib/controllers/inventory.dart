import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:winery_shop/models/dealer.dart';
import '../models/category.dart';
import '../misc/constants.dart';
import '../misc/dependencies.dart';
import '../misc/enums.dart';
import '../models/product.dart';
import '../models/product.dart' as product_model;

class Inventory extends GetxController {
  SB sb = SB.instance;
  Rx<TextEditingController> name = TextEditingController().obs,
      landingPrice = TextEditingController().obs,
      retailPrice = TextEditingController().obs,
      mrp = TextEditingController().obs,
      category = TextEditingController().obs,
      dealer = TextEditingController().obs,
      stock = TextEditingController().obs;
  RxBool loading = true.obs, processing = false.obs;
  RxList<product_model.Product> allProducts = <product_model.Product>[].obs,
      filteredList = <product_model.Product>[].obs;
  Rx<Filter> filterBy = Filter.stockAsc.obs;
  Rx<Category?> selectedCategory = null.obs;
  Rx<Dealer?> selectedDealer = null.obs;
  Rx<TextEditingController> searchController =
      TextEditingController().obs; // search textbox controller

  // get all products
  fetchAllProducts() async {
    loading(true);
    allProducts.clear();
    filteredList.clear();

    debugPrint('>> getting all products');
    try {
      await sb.supabase.client
          .from(products)
          .select()
          .then((val) {
            allProducts.addAll(
              val.map((e) => product_model.Product.fromJson(e)).toList(),
            );
            debugPrint('>> ${allProducts.length} products in total');
          })
          .catchError((e) => throw e);
    } catch (e) {
      allProducts.clear();
      filteredList.clear();
      debugPrint('>> error getting all products');
    } finally {
      // searchController.value.clear(); // reset search controller
      loading(false);
    }
  }

  // fetch product as user's query
  Future<void> fetchProducts() async {
    loading(true);
    filteredList.clear();

    try {
      // for dealer section
      if (selectedDealer.value != null) {
        if (searchController.value.text.isNotEmpty) {
          debugPrint(
            '>> dealer(${selectedDealer.value!.name}) + search(${searchController.value.text})',
          );
          await sb.supabase.client
              .from(products)
              .select()
              .ilike('name', '%${searchController.value.text}%')
              .filter('dealer', 'eq', selectedDealer.value!.name)
              .then((val) {
                filteredList(
                  val.map((e) => product_model.Product.fromJson(e)).toList(),
                );
              })
              .catchError((e) => throw e);
          // filteredList.addAll(
          //   allProducts
          //       .where(
          //         (p) =>
          //             p.name.toString().isCaseInsensitiveContainsAny(
          //               searchController.value.text,
          //             ) &&
          //             p.dealer == selectedDealer.value!.name,
          //       )
          //       .toList(),
          // );
        } else {
          debugPrint('>> dealer(${selectedDealer.value!.name})');
          await sb.supabase.client
              .from(products)
              .select()
              // .like('name', '%${searchController.value.text}%')
              .filter('dealer', 'eq', selectedDealer.value!.name)
              .then((val) {
                filteredList(
                  val.map((e) => product_model.Product.fromJson(e)).toList(),
                );
              })
              .catchError((e) => throw e);
          filteredList.addAll(
            allProducts
                .where((p) => p.dealer == selectedDealer.value!.name)
                .toList(),
          );
        }
      }
      // for category section
      else if (selectedCategory.value != null) {
        if (searchController.value.text.isNotEmpty) {
          debugPrint(
            '>> category(${selectedCategory.value!.name}) + search(${searchController.value.text})',
          );
          await sb.supabase.client
              .from(products)
              .select()
              .ilike('name', '%${searchController.value.text}%')
              .filter('type', 'eq', selectedCategory.value!.name)
              .then((val) {
                filteredList(
                  val.map((e) => product_model.Product.fromJson(e)).toList(),
                );
              })
              .catchError((e) => throw e);
          // filteredList.addAll(
          //   allProducts
          //       .where(
          //         (p) =>
          //             p.name.toString().isCaseInsensitiveContainsAny(
          //               searchController.value.text,
          //             ) &&
          //             p.category == selectedCategory.value!.name,
          //       )
          //       .toList(),
          // );
        } else {
          debugPrint('>> category(${selectedCategory.value!.name})');
          await sb.supabase.client
              .from(products)
              .select()
              .filter('type', 'eq', selectedCategory.value!.name)
              .then((val) {
                filteredList(
                  val.map((e) => product_model.Product.fromJson(e)).toList(),
                );
              })
              .catchError((e) => throw e);
          filteredList.addAll(
            allProducts
                .where((p) => p.dealer == selectedDealer.value!.name)
                .toList(),
          );
          // filteredList.addAll(
          //   allProducts
          //       .where((p) => p.category == selectedCategory.value!.name)
          //       .toList(),
          // );
        }
      }
      // normal search section
      else {
        debugPrint('>> search(${searchController.value.text})');
        await sb.supabase.client
            .from(products)
            .select()
            .ilike('name', '%${searchController.value.text}%')
            .then((val) {
              filteredList(
                val.map((e) => product_model.Product.fromJson(e)).toList(),
              );
            })
            .catchError((e) => throw e);
        // filteredList.addAll(
        //   allProducts
        //       .where(
        //         (p) => p.name.toString().isCaseInsensitiveContainsAny(
        //           searchController.value.text,
        //         ),
        //       )
        //       .toList(),
        // );
      }
    } catch (e) {
      debugPrint('>> error getting products: ${e.toString()}');
    } finally {
      // filteredList(tempList);
      // sortList();
      debugPrint('>> ${filteredList.length} product found');
      // debugPrint('>> ${allProducts.length} products in total');
      loading(false);
    }
  }

  filterList() {
    if (selectedCategory.value == null) {
      filteredList.value = allProducts;
    } else {
      filteredList.value = allProducts
          .where((e) => e.category == selectedCategory.value!.name)
          .toList();
    }
    sortList();
  }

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

  resetInventory({bool fetch = false}) async {
    searchController.value.clear(); // reset search controller
    if (fetch) {
      await fetchAllProducts(); // get all products
      filteredList(allProducts);
    } else {
      filteredList.clear();
    }
  }

  Future<bool> addNewItem({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from(products)
          .insert(productToJson(product))
          .then((val) {
            debugPrint('>> product added successfully!');
            // return true;
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error adding product: ${e.toString()}');
      rethrow;
    } finally {
      await fetchAllProducts();
      processing(false);
    }
    return true;
  }

  Future<bool> updateItem({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from(products)
          .update({
            'name': product.name.toString(),
            'retail': product.retailPrice.toString(),
            'mrp': product.mrp.toString(),
            'type': product.category.toString(),
            'dealer': product.dealer.toString(),
            'stock': product.stock.toString(),
            'VAT': product.includeVat.toString(),
          })
          .eq('id', product.id)
          .catchError((e) => throw e);
      debugPrint('>> updated successfully!');
    } catch (e) {
      debugPrint('>> error updating product: ${e.toString()}');
      rethrow;
    } finally {
      await fetchAllProducts();
      await fetchProducts();
      processing(false);
    }
    return true;
  }
}
