import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/account.dart';
import '../../../controllers/cart.dart';
import '../../../controllers/categories.dart';
import '../../../controllers/home.dart' as controller_home;
import '../../../controllers/inventory.dart' as controller_inventory;
import 'customer_home_category_tile.dart';

class CustomerHomeProductList extends StatelessWidget {
  CustomerHomeProductList({super.key});

  final searchKey = GlobalKey<FormState>();

  // home controller
  final homeController = Get.put(controller_home.Home());

  // account controller
  final Account accountController = Get.find<Account>();

  final controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );

  final Categories categories = Get.put(Categories(), permanent: true);

  final Cart cart = Get.put(Cart(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ListView.separated(
        physics: AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: categories.categories
            .where((cat) => cat.show)
            .toList()
            .length,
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
