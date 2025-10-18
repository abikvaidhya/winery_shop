import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../misc/constants.dart';
import '../misc/storage_helper.dart';
import '../misc/dependencies.dart';

class Login extends GetxController {
  Rx<TextEditingController> userId = TextEditingController().obs,
      password = TextEditingController().obs;
  User? appUser;
  Session? appSession;
  RxBool processing = true.obs, rememberLogin = false.obs, obscure = true.obs;

  final sb = SB.instance.supabase.client; // supabase instance
  RxMap<String, dynamic> myPackageData = <String, dynamic>{}.obs;

  getVersion() {
    PackageInfo.fromPlatform().then((value) {
      myPackageData(value.data);
    });
    processing(false);
  }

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
