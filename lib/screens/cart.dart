import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/cart.dart' as cart_controller;
import 'package:winery_shop/screens/order.dart';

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
          IconButton(
            onPressed: () {
              cartController.clearCart();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: const Text('Cart cleared')));
              Get.back();
            },
            icon: Icon(Icons.cleaning_services_rounded),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 10,
          children: [
            Obx(
              () => Text(
                'Total: Rs.${cartController.cart.value.total.toStringAsFixed(2)}/-',
                style: TextStyle(fontSize: 20),
              ),
            ),
            ElevatedButton(
              onPressed: () => Get.to(() => OrderConfirmation()),
              child: Text('Confirm', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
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
                      hoverColor: Colors.brown,
                      title: Text(
                        cartController.cart.value.products[index].name,
                      ),
                      subtitle: Text(
                        '${cartController.cart.value.products[index].mrp.toStringAsFixed(2)} x ${cartController.cart.value.products[index].qty}',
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
