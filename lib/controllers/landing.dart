import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/storage_helper.dart';
import '../misc/constants.dart';
import '../misc/dependencies.dart';
import '../screens/home.dart';
import '../screens/login.dart';

class Landing extends GetxController {
  RxBool isMobile = true.obs;
  final sb = SB.instance.supabase.client; // supabase instance
  StorageHelper storage = StorageHelper();

  @override
  onInit() {
    super.onInit();
    checkSession();
  }

  checkSession() async {
    String? id = await storage.retrieve(appUserId);
    String? pass = await storage.retrieve(appUserPassword);

    if (id != null && pass != null) {
      try {
        await sb.auth.signInWithPassword(email: id, password: pass).then((e) {
          if (e.user == null) throw 'User not found';
          Future.delayed(const Duration(seconds: 2), () {
            Get.offAll(() => Home());
          });
        });
      } catch (e) {
        debugPrint('>> error logging in: ${e.toString()}');
        Get.offAll(() => Login());
      }
    } else {
      Get.offAll(() => Login());
    }
  }
}
