import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/home.dart';
import 'package:winery_shop/screens/login.dart';
import 'package:winery_shop/controllers/landing.dart' as landing_controller;

class Landing extends StatefulWidget {
  const Landing({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  State<Landing> createState() => _LandingState();
}

class _LandingState extends State<Landing> {
  landing_controller.Landing landingController = Get.put(
    landing_controller.Landing(),
  );

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 2), () {
      if (widget.isDesktop) {
        Get.offAll(() => Login());
      } else {
        Get.offAll(() => Home());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: const CircularProgressIndicator()));
  }
}
