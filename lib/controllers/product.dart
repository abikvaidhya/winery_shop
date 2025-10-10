import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/dependencies.dart';
import '../models/product.dart' as product_model;

class Product extends GetxController {
  RxList<product_model.Product> products = <product_model.Product>[].obs,
      allProducts = <product_model.Product>[].obs,
      filteredProducts = <product_model.Product>[].obs;
  RxBool loadingProducts = false.obs;
  SB sb = SB.instance;
  Rx<TextEditingController> searchController = TextEditingController().obs;

  @override
  onInit() {
    super.onInit();
    fetchAllProducts();
  }

  fetchAllProducts() async {
    loadingProducts(true);
    allProducts.clear();
    try {
      await sb.supabase.client
          .from('products')
          .select()
          .then((val) {
            allProducts(
              val.map((e) => product_model.Product.fromJson(e)).toList(),
            );
          })
          .catchError((e) => throw e);
    } catch (e) {
      allProducts.clear();
      debugPrint('>> error getting all products');
    } finally {
      loadingProducts(false);
    }
  }

  Future<void> fetchProduct({String? category}) async {
    loadingProducts(true);
    products.clear();

    try {
      if (category != null) {
        await sb.supabase.client
            .from('products')
            .select()
            .like('name', '%${searchController.value.text}%')
            .filter('type', 'eq', category)
            .then((val) {
              products(
                val.map((e) => product_model.Product.fromJson(e)).toList(),
              );
            })
            .catchError((e) => throw e);
      } else {
        await sb.supabase.client
            .from('products')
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
      loadingProducts(false);
    }
  }
}
