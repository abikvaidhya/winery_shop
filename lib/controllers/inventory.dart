import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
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
            allProducts(
              val.map((e) => product_model.Product.fromJson(e)).toList(),
            );
          })
          .catchError((e) => throw e);
    } catch (e) {
      allProducts.clear();
      filteredList.clear();
      debugPrint('>> error getting all products');
    } finally {
      loading(false);
    }

    // if (allProducts.isNotEmpty) {
    //   filteredList(allProducts);
    //   sortList();
    // }
  }

  // fetch product as user's query
  Future<void> fetchProducts({String? query, bool isCategory = true}) async {
    loading(true);
    // List<product_model.Product> tempList = <product_model.Product>[];
    // tempList.clear();
    filteredList.clear();

    try {
      if (query != null) {
        filteredList.addAll(
          allProducts
              .where(
                (p) =>
                    p.name.toLowerCase().contains(
                      searchController.value.text.toLowerCase(),
                    ) &&
                    (isCategory
                        ? p.category.toLowerCase().contains(query.toLowerCase())
                        : p.dealer.toLowerCase().contains(query.toLowerCase())),
              )
              .toList(),
        );
        // await sb.supabase.client
        //     .from(products)
        //     .select()
        //     .like('name', '%${searchController.value.text}%')
        //     .filter((isCategory) ? 'type' : 'dealer', 'eq', query)
        //     .then((val) {
        //       tempList.addAll(
        //         val.map((e) => product_model.Product.fromJson(e)).toList(),
        //       );
        //     })
        //     .catchError((e) => throw e);
      } else {
        filteredList.addAll(
          allProducts
              .where(
                (p) => p.name.toLowerCase().contains(
                  searchController.value.text.toLowerCase(),
                ),
              )
              .toList(),
        );
        // await sb.supabase.client
        //     .from(products)
        //     .select()
        //     .ilike('name', '%${searchController.value.text}%')
        //     .then((val) {
        //       tempList.addAll(
        //         val.map((e) => product_model.Product.fromJson(e)).toList(),
        //       );
        //     })
        //     .catchError((e) => throw e);
      }
      debugPrint('>> ${filteredList.length} product found');
    } catch (e) {
      debugPrint('>> error getting products: ${e.toString()}');
    } finally {
      // filteredList(tempList);
      // sortList();
      loading(false);
    }
  }

  filterList() {
    if (selectedCategory.value == null) {
      filteredList(allProducts);
    } else {
      filteredList(
        allProducts
            .where((e) => e.category == selectedCategory.value!.name)
            .toList(),
      );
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
          })
          .eq('id', product.id)
          .catchError((e) => throw e);
      debugPrint('>> updated successfully!');
    } catch (e) {
      debugPrint('>> error updating product: ${e.toString()}');
      rethrow;
    } finally {
      await fetchAllProducts();
      fetchProducts();
      processing(false);
    }
    return true;
  }
}
