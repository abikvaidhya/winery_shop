import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/account.dart';

class LandingScreen extends StatelessWidget {
  LandingScreen({super.key});

  // account controller
  final Account accountController = Get.put(Account(), permanent: true);

  @override
  Widget build(BuildContext context) {
    accountController.checkSession();
    return Scaffold(body: Center(child: const CircularProgressIndicator()));
  }
}
