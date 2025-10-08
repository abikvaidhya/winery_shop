import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/landing.dart' as landing_controller;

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
    landingController.checkSession(isDesktop: widget.isDesktop);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: const CircularProgressIndicator()));
  }
}
