import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../misc/dependencies.dart';
import '../models/product.dart';

class Inventory extends GetxController {
  SB sb = SB.instance;
  Rx<TextEditingController> name = TextEditingController().obs,
      landingPrice = TextEditingController().obs,
      retailPrice = TextEditingController().obs,
      mrp = TextEditingController().obs,
      category = TextEditingController().obs,
      dealer = TextEditingController().obs,
      stock = TextEditingController().obs;
  RxBool processing = false.obs;

  Future<bool> addNewItem({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from('products')
          .insert(productToJson(product))
          .then((val) {
            debugPrint('>> product added successfully!');
            return true;
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error adding product: ${e.toString()}');
    } finally {
      processing(false);
    }

    return false;
  }

  Future<bool> updateItem({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from('products')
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
