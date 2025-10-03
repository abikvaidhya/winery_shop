import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:winery_shop/misc/constants.dart';
import 'package:winery_shop/misc/storage_helper.dart';
import 'package:winery_shop/screens/components/snackbar.dart';
import 'package:winery_shop/screens/home.dart';
import '../misc/dependencies.dart';

class Login extends GetxController {
  Rx<TextEditingController> userId = TextEditingController().obs,
      password = TextEditingController().obs;
  User? appUser;
  Session? appSession;
  RxBool loading = false.obs, rememberLogin = false.obs;

  final sb = SB.instance.supabase.client; // supabase instance

  login() async {
    loading(true);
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
            DisplaySnackBar().show(
              title: 'Success',
              message: 'Login Successful!',
            );

            Future.delayed(const Duration(seconds: 2), () {
              Get.offAll(() => Home());
            });
          });
    } catch (e) {
      debugPrint('>> error logging in: ${e.toString()}');
      DisplaySnackBar().show(
        title: 'Error',
        message: e.toString(),
        error: true,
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
      DisplaySnackBar().show(
        title: 'Error',
        message: "Couldn't save your credentials at the moment",
        error: true,
      );

      rethrow;
    }
  }
}
