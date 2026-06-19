import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/account.dart';
import '../../../controllers/cart.dart';
import '../../../controllers/categories.dart';
import '../../../controllers/inventory.dart' as controller_inventory;
import '../../../controllers/home.dart' as controller_home;
import 'customer_home_category_tile.dart';

class CustomerHomeProductList extends StatefulWidget {
  const CustomerHomeProductList({super.key});

  @override
  State<CustomerHomeProductList> createState() => _CustomerHomeProductListState();
}

class _CustomerHomeProductListState extends State<CustomerHomeProductList> {
  final searchKey = GlobalKey<FormState>();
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
    return Obx(
        ()=> ListView.separated(
        physics: AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: categories.categories.where((cat) => cat.show).toList().length,
        itemBuilder: (BuildContext context, int index) {
          var cat = categories.categories
              .where((cat) => cat.show)
              .toList()[index];
          return CustomerHomeCategoryTile(category: cat);
        },
        separatorBuilder: (BuildContext context, int index) {
          return SizedBox(height: 10);
        },
      ),
    );
  }
}
