import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/dependencies.dart';
import 'package:winery_shop/models/dealer.dart';
import 'package:winery_shop/models/product.dart';

class Inventory extends GetxController {
  SB sb = SB.instance;
  Rx<TextEditingController> name = TextEditingController().obs,
      landingPrice = TextEditingController().obs,
      mrp = TextEditingController().obs,
      category = TextEditingController().obs,
      dealer = TextEditingController().obs,
      stock = TextEditingController().obs;
  RxList<Dealer> dealers = <Dealer>[].obs;
  RxBool loadingDealers = true.obs, processing = false.obs;

  @override
  onInit() {
    super.onInit();
    getDealers();
  }

  getDealers() async {
    dealers.clear();
    loadingDealers(true);
    try {
      await sb.supabase.client
          .from('dealers')
          .select()
          .then((val) {
            dealers(val.map((e) => Dealer.fromJson(e)).toList());
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error getting dealers: ${e.toString()}');
      dealers.clear();
    } finally {
      dealers.refresh();
      loadingDealers(false);
    }
  }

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
      // debugPrint(
      //   '>> product ID: ${product.id}\nname: ${product.name.toString()}\nretail: ${product.retailPrice.toString()}\nmrp: ${product.mrp.toString()}\ntype: ${product.category.toString()}\ndealer: ${product.dealer.toString()}\nstock: ${product.stock.toString()}\n',
      // );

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
      return true;
    } catch (e) {
      debugPrint('>> error updating product: ${e.toString()}');
    } finally {
      processing(false);
    }

    return false;
  }
}
