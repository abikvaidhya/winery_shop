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
  RxBool processing = false.obs, rememberLogin = false.obs;

  final sb = SB.instance.supabase.client; // supabase instance

  Future<bool> login() async {
    processing(true);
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
          });
    } catch (e) {
      debugPrint('>> error logging in: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }

  saveCreds() {
    StorageHelper storageHelper = StorageHelper();
    try {
      storageHelper.write(userId.value.text, appUserId);
      storageHelper.write(password.value.text, appUserPassword);
    } catch (e) {
      debugPrint('>> error saving credentials: ${e.toString()}');
      rethrow;
    }
  }
}
