import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:winery_shop/misc/constants.dart';
import 'package:winery_shop/misc/storage_helper.dart';
import 'package:winery_shop/screens/home.dart';
import '../misc/dependencies.dart';

class Login extends GetxController {
  Rx<TextEditingController> userId = TextEditingController().obs,
      password = TextEditingController().obs;
  User? appUser;
  Session? appSession;
  RxBool loading = false.obs, rememberLogin = true.obs;

  final sb = SB.instance.supabase.client; // supabase instance

  login() async {
    loading(true);
    // debugPrint('>> login:\n${userId.value.text}\n${password.value.text}');
    try {
      await sb.auth
          .signInWithPassword(
            email: userId.value.text,
            password: password.value.text,
          )
          .catchError((e) => throw e.message)
          .then((e) {
            if (e.user == null) throw 'User not found';
            appSession = e.session;
            appUser = e.user;

            if (rememberLogin.value) saveCreds();

            Get.snackbar(
              "Success",
              'Login successful!',
              icon: Icon(Icons.person, color: Colors.white),
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              borderRadius: 20,
              margin: EdgeInsets.all(5),
              colorText: Colors.white,
              duration: Duration(seconds: 3),
              isDismissible: true,
              forwardAnimationCurve: Curves.easeOutBack,
            );

            Get.offAll(() => Home());
          });
    } catch (e) {
      debugPrint('>> error logging in: ${e.toString()}');
      Get.snackbar(
        "Error",
        e.toString(),
        icon: Icon(Icons.person, color: Colors.white),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        borderRadius: 20,
        margin: EdgeInsets.all(5),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
    } finally {
      loading(false);
    }
  }

  saveCreds() {
    StorageHelper storageHelper = StorageHelper();
    try {
      storageHelper.write(userId.value.text, appUserId);
      storageHelper.write(password.value.text, appUserPassword);
    } catch (e) {
      debugPrint('>> error saving credentials: ${e.toString()}');

      Get.snackbar(
        "Error",
        "Couldn't save your credentials at the moment",
        icon: Icon(Icons.person, color: Colors.white),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        borderRadius: 20,
        margin: EdgeInsets.all(5),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
      rethrow;
    }
  }

  logout() {
    sb.auth.signOut();
    Get.offAll(() => Login());
  }
}
