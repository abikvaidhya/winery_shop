import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/account.dart';
import '../../controllers/cart.dart';
import '../../controllers/inventory.dart';
import '../../models/product.dart' as product_model;
import '../product_detail.dart';

class ProductsTile extends StatefulWidget {
  const ProductsTile({
    super.key,
    required this.product,
    this.isInventory = false,
  });

  final product_model.Product product;
  final bool isInventory;

  @override
  State<ProductsTile> createState() => _ProductsTileState();
}

class _ProductsTileState extends State<ProductsTile> {
  Inventory inventory = Get.find<Inventory>(); // inventory controller
  Cart cart = Get.find<Cart>(); // cart controller
  Account account = Get.find<Account>(); // account controller

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.brown.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: Text(widget.product.name),
      onTap: () => widget.isInventory
          ? Get.to(() => ProductDetail(product: widget.product))
          : account.userRole.value.customer || account.userRole.value.sales
          ? null
          : cart.updateCart(product: widget.product),
      subtitle: Text(
        (widget.isInventory)
            ? 'Rs. ${widget.product.mrp} | Stock: ${widget.product.stock}'
            : 'Rs. ${widget.product.mrp} | ${widget.product.category.capitalizeFirst}',
      ),
      trailing:
          (widget.isInventory ||
              (account.userRole.value.customer || account.userRole.value.sales))
          ? null
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton(
                  onPressed: () => cart.updateCart(product: widget.product),
                  icon: Icon(Icons.add_circle_outline),
                ),
                Obx(
                  () =>
                      (cart.cart.value.products.indexWhere(
                            (e) => widget.product.id == e.id,
                          ) !=
                          -1)
                      ? Text(
                          cart
                              .cart
                              .value
                              .products[cart.cart.value.products.indexWhere(
                                (e) => widget.product.id == e.id,
                              )]
                              .qty
                              .toString(),
                          style: TextStyle(fontSize: 20),
                        )
                      : SizedBox.shrink(),
                ),
                IconButton(
                  onPressed: () =>
                      cart.updateCart(product: widget.product, add: false),
                  icon: Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
    );
  }
}
