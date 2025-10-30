import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart.dart' as cart_controller;
import '../screens/sales_order.dart';

class Cart extends StatefulWidget {
  const Cart({super.key});

  @override
  State<Cart> createState() => _CartState();
}

class _CartState extends State<Cart> {
  cart_controller.Cart cartController = Get.find<cart_controller.Cart>();

  @override
  Widget build(BuildContext context) {
    debugPrint('>> total amount: ${cartController.cart.value.total.value}');
    debugPrint(
      '>> retail amount: ${cartController.cart.value.grossTotal.value}',
    );
    debugPrint('>> discount %: ${cartController.cart.value.discount.value}');
    debugPrint(
      '>> discount amount: ${cartController.cart.value.discountAmount.value}',
    );
    debugPrint('>> net amount: ${cartController.cart.value.netTotal.value}');

    return Scaffold(
      appBar: AppBar(
        title: Text('Cart'),
        centerTitle: true,
        actions: [
          if (cartController.cart.value.products.isNotEmpty)
            IconButton(
              onPressed: () {
                cartController.clearCart();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: const Text('Cart cleared')));
              },
              icon: Icon(Icons.delete_forever),
            ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(10),
        child: (cartController.cart.value.products.isNotEmpty)
            ? Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 10,
                children: [
                  Obx(
                    () => Text(
                      'Total: Rs ${cartController.cart.value.total.toStringAsFixed(2)}/-',
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.to(() => SalesOrder()),
                    child: Text('Confirm', style: TextStyle(fontSize: 18)),
                  ),
                ],
              )
            : null,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          children: [
            Expanded(
              child: Obx(
                () => ListView.separated(
                  itemCount: cartController.cart.value.products.length,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    return ListTile(
                      tileColor: Colors.brown.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 10,
                      ),
                      hoverColor: Colors.brown,
                      title: Text(
                        cartController
                            .cart
                            .value
                            .products[index]
                            .name
                            .capitalizeFirst!,
                        style: TextStyle(fontSize: 20),
                      ),
                      subtitle: Text(
                        'Per piece: ${cartController.cart.value.products[index].mrp.toStringAsFixed(2)}\nItem total: ${(cartController.cart.value.products[index].mrp * cartController.cart.value.products[index].qty).toStringAsFixed(2)}',
                      ),
                      leading: IconButton(
                        onPressed: () => cartController.removeItem(
                          product: cartController.cart.value.products[index],
                        ),
                        icon: Icon(Icons.delete),
                      ),
                      trailing: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => cartController.updateCart(
                              product:
                                  cartController.cart.value.products[index],
                            ),
                            icon: Icon(Icons.add_circle_outline),
                          ),
                          Text(
                            '${cartController.cart.value.products[index].qty}',
                            style: TextStyle(fontSize: 20),
                          ),
                          IconButton(
                            onPressed: () => cartController.updateCart(
                              product:
                                  cartController.cart.value.products[index],
                              add: false,
                            ),
                            icon: Icon(Icons.remove_circle_outline),
                          ),
                        ],
                      ),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(height: 20);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
