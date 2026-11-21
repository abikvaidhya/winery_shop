import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/account.dart';
import '../../controllers/cart.dart';
import '../../controllers/inventory.dart';
import '../../misc/custom_theme_data.dart';
import '../../models/product.dart' as product_model;

class ProductsTile extends StatelessWidget {
  ProductsTile({super.key, required this.product});

  // inventory controller
  final Inventory inventoryController = Get.find<Inventory>();

  // cart controller
  final Cart cartController = Get.find<Cart>();

  // account controller
  final Account accountController = Get.find<Account>();

  // product model
  final product_model.Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 5),
        leading: SizedBox.shrink(),
        tileColor: Colors.brown.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Row(
          spacing: 10,
          children: (accountController.isMobile.value)
              ? [
                  Expanded(
                    child: Text(
                      product.name,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      style: customThemeData(context).textTheme.labelSmall!
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ]
              : [
                  Text(
                    product.name,
                    style: customThemeData(context).textTheme.labelSmall!
                        .copyWith(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '(${product.unitAmount} ${product.unit})',
                    style: customThemeData(context).textTheme.bodyLarge!
                        .copyWith(
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
        ),
        onTap: () => accountController.userRole.value.sales
            ? null
            : cartController.updateCart(product: product),
        subtitle: Text(
          'Rs. ${product.mrp}',
          style: customThemeData(context).textTheme.bodyMedium,
        ),
        trailing: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Obx(
              () =>
                  (cartController.cart.value.products.indexWhere(
                        (e) => product.id == e.id,
                      ) !=
                      -1)
                  ? Text(
                      cartController
                          .cart
                          .value
                          .products[cartController.cart.value.products
                              .indexWhere((e) => product.id == e.id)]
                          .qty
                          .toString(),
                      style: TextStyle(fontSize: 20),
                    )
                  : SizedBox.shrink(),
            ),
            IconButton(
              onPressed: () =>
                  cartController.updateCart(product: product, add: false),
              icon: Icon(Icons.remove_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
