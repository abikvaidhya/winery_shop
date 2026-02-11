import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/constants.dart';
import '../models/saving.dart' as model_saving;
import '../misc/dependencies.dart';

class Saving extends GetxController {
  SB sb = SB.instance;
  Rx<TextEditingController> amount = TextEditingController().obs,
      to = TextEditingController(text: 'jay manakamana').obs;
  Rx<model_saving.Saving> depositSlip = model_saving.Saving(
    id: (-1),
    amount: 0.0,
    to: 'jay manakamana',
  ).obs;
  RxBool processing = false.obs;

  Future<bool> depositMoney() async {
    processing(true);
    try {
      depositSlip.value.to = (to.value.text);
      depositSlip.value.amount = double.parse(amount.value.text);

      await sb.supabase.client
          .from(saving)
          .insert(model_saving.savingToJson(depositSlip.value))
          .catchError((e) => throw e);
    } catch (e) {
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }
}
