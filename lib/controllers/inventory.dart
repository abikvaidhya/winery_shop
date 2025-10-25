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
  RxList<product_model.Product> allProduct = <product_model.Product>[].obs,
      filteredList = <product_model.Product>[].obs;
  Rx<Filter> filterBy = Filter.stockAsc.obs;
  Rx<Category?> selectedCategory = null.obs;

  fetchAllProducts() async {
    loading(true);
    allProduct.clear();
    filteredList.clear();

    debugPrint('>> getting all products');
    try {
      await sb.supabase.client
          .from(products)
          .select()
          // .order('stock', ascending: true)
          .then((val) {
            allProduct(
              val.map((e) => product_model.Product.fromJson(e)).toList(),
            );
          })
          .catchError((e) => throw e);
    } catch (e) {
      allProduct.clear();
      filteredList.clear();
      debugPrint('>> error getting all products');
    } finally {
      loading(false);
    }

    if (allProduct.isNotEmpty) {
      filteredList(allProduct);
      sortList();
    }
  }

  filterList() {
    if (selectedCategory.value == null) {
      filteredList(allProduct);
    } else {
      filteredList(
        allProduct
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
      processing(false);
    }
    return true;
  }
}
