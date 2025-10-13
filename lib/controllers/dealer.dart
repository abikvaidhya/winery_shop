import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/dependencies.dart';
import '../misc/constants.dart' as constants;
import '../models/dealer.dart' as model_dealer;

class Dealer extends GetxController {
  SB sb = SB.instance;
  RxList<model_dealer.Dealer> dealers = <model_dealer.Dealer>[].obs;
  RxBool loadingDealers = true.obs;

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
          .from(constants.dealers)
          .select()
          .then((val) {
            dealers(val.map((e) => model_dealer.Dealer.fromJson(e)).toList());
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
}
