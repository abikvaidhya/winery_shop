import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/custom_theme_data.dart';

import 'misc/dependencies.dart';
import 'view/landing.dart';

Future<void> main() async {
  await initializeDependencies(); // initialize singletons and dependencies

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Winery Shop',
      defaultTransition: Transition.rightToLeft,
      theme: customThemeData(context),
      initialRoute: '/',
      home: LandingScreen(),
    );
  }
}
