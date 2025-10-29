import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/enums.dart';
import '../controllers/sales_order.dart' as sales_order_controller;
import '../screens/home.dart';
import '../controllers/cart.dart';

class SalesOrder extends StatefulWidget {
  const SalesOrder({super.key});

  @override
  State<SalesOrder> createState() => _SalesOrderState();
}

class _SalesOrderState extends State<SalesOrder> {
  final _formKey = GlobalKey<FormState>();
  Cart cartController = Get.find<Cart>();
  sales_order_controller.SalesOrder orderController = Get.put(
    sales_order_controller.SalesOrder(),
  );

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<sales_order_controller.SalesOrder>();
  }

  @override
  Widget build(BuildContext context) {
    orderController.discountPerc.value.text = cartController.cart.value.discount
        .toStringAsFixed(2);
    orderController.discountAmount.value.text = cartController
        .cart
        .value
        .discountAmount
        .toStringAsFixed(2);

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
                spacing: 10,
                children: [
                  Text(
                    'Total: Rs.${cartController.cart.value.total.toStringAsFixed(2)} |',
                    style: TextStyle(fontSize: 20),
                  ),
                  Text(
                    '${cartController.cart.value.products.length} item(s)',
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 10,
                children: [
                  Form(
                    key: _formKey,
                    child: Container(
                      width: 150,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.brown),
                      ),
                      child: Obx(
                        () => TextFormField(
                          onTap: () {
                            orderController.discountPerc.value.clear();
                            orderController.discountAmount.value.clear();
                          },
                          enabled: !orderController.processing.value,
                          controller: orderController.discountPerc.value,
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              orderController.discountPerc.value.text = '0.0';
                            } else if (!value.isNum ||
                                double.parse(value) < 0) {
                              orderController.discountPerc.value.text = '0.0';
                              return 'Invalid number!';
                            }
                            return null;
                          },
                          onFieldSubmitted: (value) {
                            if (_formKey.currentState!.validate()) {
                              cartController.cart.value.discount(
                                double.parse(
                                  orderController.discountPerc.value.text,
                                ),
                              );
                              cartController.updateTotal();
                              orderController.discountAmount.value.text =
                                  cartController.cart.value.discountAmount
                                      .toStringAsFixed(1);
                            }
                          },
                          onTapOutside: (value) {
                            if (_formKey.currentState!.validate()) {
                              cartController.cart.value.discount(
                                double.parse(
                                  orderController.discountPerc.value.text,
                                ),
                              );
                              cartController.updateTotal();
                              orderController.discountAmount.value.text =
                                  cartController.cart.value.discountAmount
                                      .toStringAsFixed(1);
                            }
                          },
                          textAlign: TextAlign.end,
                          decoration: InputDecoration(
                            label: Text('Discount percentage'),
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // discount amount
                  Container(
                    width: 150,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.brown),
                    ),
                    child: Obx(
                      () => TextFormField(
                        onTap: () {
                          orderController.discountPerc.value.clear();
                          orderController.discountAmount.value.clear();
                        },
                        enabled: !orderController.processing.value,
                        controller: orderController.discountAmount.value,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            orderController.discountAmount.value.text = '0.0';
                          } else if (!value.isNum || double.parse(value) < 0) {
                            orderController.discountAmount.value.text = '0.0';
                            return 'Invalid number!';
                          }
                          return null;
                        },
                        onFieldSubmitted: (value) {
                          if (_formKey.currentState!.validate()) {
                            orderController.discountPerc.value.text =
                                ((double.parse(value) /
                                            cartController
                                                .cart
                                                .value
                                                .netTotal
                                                .value) *
                                        100)
                                    .toStringAsFixed(1);
                            cartController.cart.value.discount(
                              double.parse(
                                orderController.discountPerc.value.text,
                              ),
                            );
                            cartController.updateTotal();
                          }
                        },
                        onTapOutside: (value) {
                          if (_formKey.currentState!.validate()) {
                            orderController.discountPerc.value.text =
                                ((double.parse(
                                              orderController
                                                  .discountAmount
                                                  .value
                                                  .text,
                                            ) /
                                            cartController
                                                .cart
                                                .value
                                                .netTotal
                                                .value) *
                                        100)
                                    .toStringAsFixed(1);
                            cartController.cart.value.discount(
                              double.parse(
                                orderController.discountPerc.value.text,
                              ),
                            );
                            cartController.updateTotal();
                          }
                        },
                        textAlign: TextAlign.end,
                        decoration: InputDecoration(
                          label: Text('Discount amount'),
                          contentPadding: EdgeInsets.all(15),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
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
                  // Divider(indent: 30, endIndent: 30),
                  Container(
                    width: 450,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.brown),
                    ),
                    child: Center(
                      child: Obx(
                        () => Text(
                          'Rs. ${cartController.cart.value.netTotal.toStringAsFixed(2)}/-',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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
                    child: Obx(
                      () => RadioGroup<Remarks>(
                        groupValue: orderController.payment.value,
                        onChanged: (Remarks? value) {
                          orderController.payment(value);
                        },
                        child: Column(
                          children: [
                            ListTile(
                              title: const Text('Cash'),
                              leading: Radio<Remarks>(value: Remarks.cash),
                            ),
                            ListTile(
                              title: const Text('FonePay'),
                              leading: Radio<Remarks>(value: Remarks.fonepay),
                            ),
                            ListTile(
                              title: TextFormField(
                                maxLength: 15,
                                readOnly:
                                    orderController.payment.value !=
                                    Remarks.others,
                                controller:
                                    orderController.remarksController.value,
                                onTap: () {
                                  orderController.remarksController.value
                                      .clear();
                                  orderController.payment(Remarks.others);
                                },
                                keyboardType: TextInputType.text,
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 15,
                                  ),
                                  hintText: 'cash 200',
                                  hintStyle: TextStyle(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                              leading: Radio<Remarks>(value: Remarks.others),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Obx(
                      () => RadioGroup<Type>(
                        groupValue: orderController.type.value,
                        onChanged: (Type? value) {
                          orderController.type(value);
                          switch (value) {
                            case Type.lc:
                              orderController.typeController.value.text = 'lc';
                            case Type.delivery:
                              orderController.typeController.value.text =
                                  'delivery';
                            default:
                              orderController.typeController.value.text =
                                  'store';
                          }
                        },
                        child: Column(
                          children: [
                            ListTile(
                              title: const Text('Store'),
                              leading: Radio<Type>(value: Type.store),
                            ),
                            ListTile(
                              title: const Text('Lamachour'),
                              leading: Radio<Type>(value: Type.lc),
                            ),
                            ListTile(
                              title: const Text('delivery'),
                              leading: Radio<Type>(value: Type.delivery),
                            ),

                            // Container(
                            //   height: 85,
                            //   padding: EdgeInsets.symmetric(horizontal: 5),
                            //   decoration: BoxDecoration(
                            //     borderRadius: BorderRadius.circular(20),
                            //     border: Border.all(color: Colors.brown),
                            //   ),
                            //   child: Center(
                            //     child: TextFormField(
                            //       maxLength: 15,
                            //       controller:
                            //           orderController.typeController.value,
                            //       decoration: InputDecoration(
                            //         contentPadding: EdgeInsets.symmetric(
                            //           horizontal: 15,
                            //         ),
                            //         hintText: 'store',
                            //         labelText: 'Type',
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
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
