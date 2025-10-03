import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: const CircularProgressIndicator()));
  }
}
