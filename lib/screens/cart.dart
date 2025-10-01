import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/cart.dart' as cart_controller;

class Cart extends StatefulWidget {
  const Cart({super.key});

  @override
  State<Cart> createState() => _CartState();
}

class _CartState extends State<Cart> {
  cart_controller.Cart cartController = Get.find<cart_controller.Cart>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cart')),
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

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Obx(
                  () => Text(
                    'Total: ${cartController.cart.value.total}',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Obx(
                  () => Text(
                    'Discount: ${cartController.cart.value.discountAmount}',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Obx(
                  () => Text(
                    'Net Total: ${cartController.cart.value.netTotal}',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
