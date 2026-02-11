import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/category.dart';
import '../misc/dependencies.dart';
import '../misc/constants.dart' as constants;

class Categories extends GetxController {
  SB sb = SB.instance;
  RxList<Category> categories = <Category>[].obs;
  RxBool loadingCategories = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllCategories();
  }

  Future fetchAllCategories() async {
    loadingCategories(true);
    categories.clear();

    try {
      await sb.supabase.client
          .from(constants.categories)
          .select()
          .order('name', ascending: true)
          .then((val) {
            categories(val.map((e) => getCategoryFromJson(e)).toList());
          })
          .catchError((e) => throw e.message);

      debugPrint('>> category count: ${categories.length}');
    } catch (e) {
      debugPrint('>> error getting categories: ${e.toString()}');
    } finally {
      loadingCategories(false);
    }
  }
}
