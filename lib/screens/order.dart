import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/order.dart' as order_controller;
import 'package:winery_shop/screens/home.dart';
import '../controllers/cart.dart';
import 'components/snackbar.dart';

class OrderConfirmation extends StatefulWidget {
  const OrderConfirmation({super.key});

  @override
  State<OrderConfirmation> createState() => _OrderConfirmationState();
}

class _OrderConfirmationState extends State<OrderConfirmation> {
  final _formKey = GlobalKey<FormState>();
  Cart cartController = Get.find<Cart>();
  TextEditingController discountPerc = TextEditingController(text: '0.0'),
      remarksController = TextEditingController(text: 'fonepay'),
      typeController = TextEditingController(text: 'Store');
  order_controller.Order orderController = Get.put(order_controller.Order());

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<order_controller.Order>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Checkout'), centerTitle: true),
      floatingActionButton: Obx(
        () => orderController.processing.value
            ? CircularProgressIndicator()
            : ElevatedButton(
                onPressed: () async {
                  await orderController
                      .confirmOrder(cart: cartController.cart.value)
                      .then((response) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Yay! Order Completed!'),
                          ),
                        );
                        cartController.clearCart();
                        Get.offAll(() => Home());
                      })
                      .catchError((e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error! ${e.toString()}')),
                        );
                      });
                },
                child: Icon(Icons.done_all, color: Colors.green, size: 30),
              ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 20,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Item Count: ${cartController.cart.value.products.length}',
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Total: Rs.${cartController.cart.value.total.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10,
                children: [
                  Text('Discount:', style: TextStyle(fontSize: 20)),
                  Form(
                    key: _formKey,
                    child: Container(
                      width: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.brown),
                      ),
                      child: TextFormField(
                        enabled: !orderController.processing.value,
                        controller: discountPerc,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            discountPerc.text = '0.0';
                          } else if (!value.isNum || double.parse(value) < 0) {
                            discountPerc.text = '0.0';
                            return 'Invalid number!';
                          }
                          return null;
                        },
                        onFieldSubmitted: (value) {
                          if (_formKey.currentState!.validate()) {
                            cartController.cart.value.discount(
                              double.parse(discountPerc.text),
                            );
                            cartController.updateTotal();
                          }
                        },
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.all(15),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  Text('%', style: TextStyle(fontSize: 20)),
                ],
              ),
              Divider(indent: 10, endIndent: 10),
              Column(
                spacing: 5,
                children: [
                  Text(
                    'Grand Total',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Divider(indent: 30, endIndent: 30),
                  Obx(
                    () => Text(
                      'Rs.${cartController.cart.value.netTotal.toStringAsFixed(2)}/-',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(indent: 10, endIndent: 10),
              Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: Container(
                      height: 85,
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.brown),
                      ),
                      child: Center(
                        child: TextFormField(
                          maxLines: 2,
                          maxLength: 15,
                          controller: remarksController,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            hintText: 'fonepay',
                            labelText: 'Remarks',
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 85,
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.brown),
                      ),
                      child: Center(
                        child: TextFormField(
                          maxLines: 2,
                          maxLength: 15,
                          controller: typeController,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            hintText: 'store',
                            labelText: 'Type',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
