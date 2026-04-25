import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/account.dart';
import '../../controllers/cart.dart';
import '../../controllers/inventory.dart';
import '../../models/product.dart' as product_model;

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
    return Card(
      child: ListTile(
        tileColor: Colors.brown.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Row(
          spacing: 10,
          children: [
            Text(
              widget.product.name,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            Text(
              '(${widget.product.unitAmount} ${widget.product.unit})',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        onTap: () => account.userRole.value.sales
            ? null
            : cart.updateCart(product: widget.product),
        subtitle: Text('Rs. ${widget.product.mrp}'),
        trailing:
            // widget.isInventory
            //     ? Text('${widget.product.stock}', style: TextStyle(fontSize: 18)):
            Wrap(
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
      ),
    );
  }
}
