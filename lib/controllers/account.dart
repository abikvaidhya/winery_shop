import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_role.dart';
import '../misc/constants.dart';
import '../misc/dependencies.dart';
import '../screens/home.dart';

class Account extends GetxController {
  SB sb = SB.instance; // supabase instance
  RxBool processing = false.obs, obscure = true.obs, isMobile = false.obs;
  Rx<UserRole> userRole = UserRole(
    id: -1,
    admin: false,
    staff: false,
    customer: true,
    sales: false,
  ).obs;
  Rx<TextEditingController> userId = TextEditingController().obs,
      password = TextEditingController().obs;
  User? appUser;
  Session? appSession;
  RxMap<String, dynamic> myPackageData = <String, dynamic>{}.obs;

  @override
  onInit() {
    super.onInit();
    getVersion();
  }

  // get app version build version
  getVersion() {
    PackageInfo.fromPlatform().then((value) {
      myPackageData(value.data);
    });
    processing(false);
  }

  // check previous session
  checkSession({required bool isDesktop}) async {
    await Future.delayed(const Duration(seconds: 1));

    final Session? session = sb.supabase.client.auth.currentSession;

    debugPrint('>> is Desktop: $isDesktop');

    isMobile(!isDesktop);

    if (session == null) {
      // reset user roles
      userRole = UserRole(
        id: -1,
        admin: false,
        staff: false,
        customer: true,
        sales: false,
      ).obs;
      Get.offAll(() => Home());
    } else {
      appSession = session;
      appUser = session.user;
      if (await getUserRoles(id: session.user.id)) {
        Get.offAll(() => Home());
      }
    }
  }

  // login using email and password
  Future<bool> login() async {
    processing(true);
    try {
      await sb.supabase.client.auth
          .signInWithPassword(
            email: userId.value.text,
            password: password.value.text,
          )
          .catchError((e) => throw e.message)
          .then((e) async {
            if (e.user == null) throw 'User not found';
            appSession = e.session;
            appUser = e.user;

            if ((await getUserRoles(id: appUser!.id))) {
              // return true;
            } else {
              throw 'Error getting user roles';
            }
          });
    } catch (e) {
      debugPrint('>> error logging in: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }

  // fetch user roles for the roles-based permission
  Future<bool> getUserRoles({required var id}) async {
    processing(true);
    debugPrint('>> getting user roles');

    try {
      await sb.supabase.client
          .from(roles)
          .select()
          .match({'id': id})
          .single()
          .then((val) {
            // set user roles for session
            userRole(getUserRoleFromJson(val));
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error getting user roles');
      return false;
    } finally {
      processing(false);
    }

    return true;
  }

  // login
  logout() {
    debugPrint('>> signing out of the session');
    SB.instance.supabase.client.auth.signOut();
    appUser = null;
    appSession = null;
    userRole = UserRole(
      id: -1,
      admin: false,
      staff: false,
      customer: true,
      sales: false,
    ).obs;
  }
}
