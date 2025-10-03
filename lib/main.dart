import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/landing.dart';

import 'misc/dependencies.dart';

Future<void> main() async {
  await initializeDependencies();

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
      ),
      home: Landing(isDesktop: true),
    );
  }
}
