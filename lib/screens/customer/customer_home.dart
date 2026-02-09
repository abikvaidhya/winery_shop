import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/account.dart';
import '../../controllers/cart.dart';
import '../../controllers/categories.dart';
import '../../controllers/inventory.dart' as controller_inventory;
import '../../controllers/home.dart' as controller_home;

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final searchKey = GlobalKey<FormState>();

  // final sb = SB.instance.supabase.client; // supabase instance
  controller_home.Home home = Get.put(
    controller_home.Home(),
  ); // home controller
  Account account = Get.find<Account>(); // account controller
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );
  Categories categories = Get.put(Categories(), permanent: true);
  Cart cart = Get.put(Cart(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade100,
      body: const Placeholder(),
    );
  }
}
