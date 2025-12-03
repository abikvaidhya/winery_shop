import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/enums.dart';
import '../misc/dependencies.dart';
import '../misc/constants.dart' as constants;
import '../models/dealer.dart' as model_dealer;

class Dealer extends GetxController {
  SB sb = SB.instance;
  RxList<model_dealer.Dealer> allDealers = <model_dealer.Dealer>[].obs,
      filteredDealers = <model_dealer.Dealer>[].obs;
  RxBool loadingDealers = true.obs;
  Rx<Filter> filterBy = Filter.nameAsc.obs;

  // @override
  // onInit() {
  //   super.onInit();
  //   getDealers();
  // }

  // get all dealers
  getDealers({bool isPods = false}) async {
    loadingDealers(true);

    allDealers.clear();
    filteredDealers.clear();

    debugPrint('>> getting pods: $isPods');

    try {
      await sb.supabase.client
          .from(isPods ? constants.dealersPods : constants.dealers)
          .select()
          .then((val) {
            allDealers(
              val.map((e) => model_dealer.Dealer.fromJson(e)).toList(),
            );
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error getting dealers: ${e.toString()}');
    } finally {
      allDealers.refresh();
      if (allDealers.isNotEmpty) {
        filteredDealers(allDealers);
        sortList();
      }

      debugPrint('>> dealers count: ${filteredDealers.length}');
      loadingDealers(false);
    }
  }

  // sort list
  sortList() {
    switch (filterBy.value) {
      case Filter.nameAsc:
        filteredDealers.sort((a, b) => a.name.compareTo(b.name));
      case Filter.nameDesc:
        filteredDealers.sort((a, b) => b.name.compareTo(a.name));
      case Filter.stockDesc:
        filteredDealers.sort((a, b) => b.stock.compareTo(a.stock));
      default:
        filteredDealers.sort((a, b) => a.stock.compareTo(b.stock));
    }

    filteredDealers.refresh();
  }
}
