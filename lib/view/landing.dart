import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/account.dart';

class Landing extends StatefulWidget {
  const Landing({super.key, required this.isMobile});

  final bool isMobile;

  @override
  State<Landing> createState() => _LandingState();
}

class _LandingState extends State<Landing> {
  Account accounts = Get.put(Account(), permanent: true);

  @override
  void initState() {
    super.initState();
    accounts.checkSession(isDesktop: !widget.isMobile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: const CircularProgressIndicator()));
  }
}
