import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/dependencies.dart';
import '../misc/constants.dart' as constants;
import '../misc/enums.dart';
import '../models/product.dart' as product_model;

class Product extends GetxController {
  RxList<product_model.Product> products = <product_model.Product>[].obs,
      allProducts = <product_model.Product>[].obs,
      filteredProducts = <product_model.Product>[].obs;
  RxBool loadingProducts = false.obs, loadingAllProducts = false.obs;
  Rx<Filter> filterBy = Filter.mrpAsc.obs;
  SB sb = SB.instance;
  Rx<TextEditingController> searchController = TextEditingController().obs;

  @override
  onInit() {
    super.onInit();
    getAllProducts();
  }

  Future<void> getAllProducts() async {
    loadingAllProducts(true);
    allProducts.clear();

    try {
      await sb.supabase.client
          .from(constants.products)
          .select()
          .then((val) {
            allProducts(
              val.map((e) => product_model.Product.fromJson(e)).toList(),
            );
          })
          .catchError((e) => throw e);
      debugPrint('>> ${allProducts.length} product found');
    } catch (e) {
      debugPrint('>> error getting all products: ${e.toString()}');
    } finally {
      sortProducts();
      loadingAllProducts(false);
    }
  }

  Future<void> fetchProducts({String? query, bool isCategory = true}) async {
    loadingProducts(true);
    products.clear();

    try {
      if (query != null) {
        await sb.supabase.client
            .from(constants.products)
            .select()
            .like('name', '%${searchController.value.text}%')
            .filter((isCategory) ? 'type' : 'dealer', 'eq', query)
            .then((val) {
              products(
                val.map((e) => product_model.Product.fromJson(e)).toList(),
              );
            })
            .catchError((e) => throw e);
      } else {
        await sb.supabase.client
            .from(constants.products)
            .select()
            .ilike('name', '%${searchController.value.text}%')
            .then((val) {
              products(
                val.map((e) => product_model.Product.fromJson(e)).toList(),
              );
            })
            .catchError((e) => throw e);
      }
      debugPrint('>> ${products.length} product found');
    } catch (e) {
      debugPrint('>> error getting products: ${e.toString()}');
    } finally {
      filteredProducts(products);
      sortProducts();
      loadingProducts(false);
    }
  }

  sortProducts() {
    switch (filterBy.value) {
      case Filter.retailAsc:
        filteredProducts.sort((a, b) => a.retailPrice.compareTo(b.retailPrice));
      case Filter.retailDesc:
        filteredProducts.sort((a, b) => b.retailPrice.compareTo(a.retailPrice));
      case Filter.mrpDesc:
        filteredProducts.sort((a, b) => b.mrp.compareTo(a.mrp));
      case Filter.mrpAsc:
      default:
        filteredProducts.sort((a, b) => a.mrp.compareTo(b.mrp));
    }
  }
}
