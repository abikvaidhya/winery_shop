import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../misc/constants.dart' as constants;
import '../misc/dependencies.dart';
import '../models/loyalty.dart' as model_loyalty;

class Loyalty extends GetxController {
  SB sb = SB.instance;
  RxBool loading = true.obs, processing = false.obs;
  RxList<model_loyalty.Loyalty> allLoyalties = <model_loyalty.Loyalty>[].obs;
  Rx<TextEditingController> name = TextEditingController().obs,
      phone = TextEditingController().obs;
  FocusNode focusNode = FocusNode();

  Rx<model_loyalty.Loyalty?> salesCustomer = null.obs; // for sales order

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    getAllLoyalties();
  }

  getAllLoyalties() async {
    loading(true);
    allLoyalties.clear();

    try {
      await sb.supabase.client
          .from(constants.loyalty)
          .select()
          .then((val) {
            allLoyalties(
              val.map((e) => model_loyalty.getLoyaltyFromJson(e)).toList(),
            );
          })
          .catchError((e) => throw e);
      debugPrint('>> ${allLoyalties.length} customers found');
    } catch (e) {
      debugPrint('>> error getting loyalties: ${e.toString()}');
    } finally {
      // sortProducts();
      loading(false);
    }
  }

  Future<bool> updateCustomerSalesPoint() async {
    try {
      if (salesCustomer.value!.points < 5) {
        await sb.supabase.client
            .from(constants.loyalty)
            .update({'points': (salesCustomer.value!.points + 1).toString()})
            .eq('name', salesCustomer.value!.name);
      }
    } catch (e) {
      debugPrint('>> error updating customer sales point: $e');
      rethrow;
    }
    return true;
  }

  Future<bool> addCustomer({
    bool update = false,
    model_loyalty.Loyalty? customer,
  }) async {
    processing(true);
    try {
      // update customer details
      if (update) {
        await sb.supabase.client
            .from(constants.loyalty)
            .update({
              'name': name.value.text.toString(),
              'phone': phone.value.text.toString(),
            })
            .eq('name', customer!.name);
      }
      // add new customer
      else {
        model_loyalty.Loyalty loyalty = model_loyalty.Loyalty(
          id: -1,
          name: name.value.text,
          phone: phone.value.text,
          points: 0,
          created: DateTime.now(),
          lastClaimed: DateTime.now(),
          lastClaimedBy: '',
          totalClaims: 0,
        );

        await sb.supabase.client
            .from(constants.loyalty)
            .insert(model_loyalty.loyaltyToJson(loyalty))
            .catchError((e) => throw e);
      }

      name.value.clear();
      phone.value.clear();
    } catch (e) {
      debugPrint('>> error adding customer loyalty: $e');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }
}
