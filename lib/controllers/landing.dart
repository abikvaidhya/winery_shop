import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../misc/storage_helper.dart';
import '../misc/constants.dart';
import '../misc/dependencies.dart';
import '../screens/home.dart';
import '../screens/login.dart';

class Landing extends GetxController {
  RxBool isMobile = true.obs;
  final sb = SB.instance.supabase.client; // supabase instance
  StorageHelper storage = StorageHelper();

  checkSession({required bool isDesktop}) async {
    String? id = await storage.retrieve(appUserId);
    String? pass = await storage.retrieve(appUserPassword);

    final Session? session = sb.auth.currentSession;

    debugPrint('>> is Desktop: $isDesktop');

    if (session == null) {
      if (id != null && pass != null) {
        if (!isDesktop) {
          try {
            await sb.auth.signInWithPassword(email: id, password: pass).then((
              e,
            ) {
              if (e.user == null) throw 'User not found';
              Get.offAll(() => Home());
            });
          } catch (e) {
            debugPrint('>> error logging in: ${e.toString()}');
            Get.offAll(() => Login());
          }
        } else {
          Get.offAll(() => Login());
        }
      } else {
        Get.offAll(() => Login());
      }
    } else {
      Get.offAll(() => Home());
    }
  }
}
