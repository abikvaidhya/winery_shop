import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/loyalty.dart';
import '../misc/enums.dart';
import '../controllers/sales_order.dart' as sales_order_controller;
import '../controllers/cart.dart';
import '../models/cart.dart' as models_cart;
import '../models/loyalty.dart' as models_loyalty;
import 'components/qr.dart';

class SalesOrder extends StatefulWidget {
  const SalesOrder({super.key});

  @override
  State<SalesOrder> createState() => _SalesOrderState();
}

class _SalesOrderState extends State<SalesOrder> {
  final _formKey = GlobalKey<FormState>();
  sales_order_controller.SalesOrder orderController = Get.put(
    sales_order_controller.SalesOrder(),
  );
  Cart cartController = Get.put(Cart());
  Loyalty loyaltyController = Get.put(Loyalty());

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<sales_order_controller.SalesOrder>();
    Get.delete<Cart>();
    Get.delete<Loyalty>();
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
      floatingActionButton: CircleAvatar(
        child: IconButton(onPressed: Qr().showQR, icon: Icon(Icons.qr_code)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniStartFloat,
      appBar: AppBar(
        title: Text('Checkout'),
        centerTitle: true,
        actions: (cartController.cart.value.products.isNotEmpty)
            ? [
                IconButton(
                  onPressed: () {
                    cartController.clearCart();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: const Text('Cart cleared')),
                    );
                  },
                  icon: Icon(Icons.delete_forever),
                ),
              ]
            : [],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 10.0),
        child: Obx(
          () => orderController.processing.value
              ? Center(child: CircularProgressIndicator())
              : Row(
                  spacing: 20,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        displayBottomSheet(cart: cartController.cart.value);
                      },
                      child: Text(
                        'Post Credit',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        await orderController
                            .confirmOrder(cart: cartController.cart.value)
                            .then((response) async {
                              if (loyaltyController.salesCustomer.value !=
                                      null &&
                                  cartController
                                          .cart
                                          .value
                                          .discountAmount
                                          .value ==
                                      0.0) {
                                // applying loyalty
                                await loyaltyController
                                    .updateCustomerSalesPoint()
                                    .then((e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                            'Yay! Order Completed!',
                                          ),
                                        ),
                                      );
                                    });
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Yay! Order Completed!',
                                    ),
                                  ),
                                );
                              }
                              cartController.clearCart();
                            })
                            .catchError((e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error! ${e.toString()}'),
                                ),
                              );
                            });
                      },
                      child: Text(
                        'Complete Order',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Column(
            spacing: 20,
            children: [
              // cart items
              Obx(
                () => ListView.separated(
                  itemCount: cartController.cart.value.products.length,
                  physics: NeverScrollableScrollPhysics(),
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
              Divider(),

              // loyalty customer selection option
              Obx(
                () =>
                    (cartController.cart.value.netTotal >= 1100 &&
                        cartController.cart.value.discountAmount.value == 0.0)
                    ? Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 5,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Autocomplete<models_loyalty.Loyalty>(
                                textEditingController:
                                    loyaltyController.name.value,
                                focusNode: loyaltyController.focusNode,
                                optionsBuilder:
                                    (TextEditingValue textEditingValue) {
                                      if (textEditingValue.text == '') {
                                        return const Iterable<
                                          models_loyalty.Loyalty
                                        >.empty();
                                      }
                                      return loyaltyController.allLoyalties
                                          .where((
                                            models_loyalty.Loyalty customer,
                                          ) {
                                            return (customer.name
                                                .toLowerCase()
                                                .contains(
                                                  textEditingValue.text
                                                      .toLowerCase(),
                                                ));
                                          });
                                    },
                                displayStringForOption:
                                    (models_loyalty.Loyalty customer) =>
                                        customer.name,
                                onSelected: (models_loyalty.Loyalty selection) {
                                  loyaltyController.salesCustomer = selection
                                      .obs; // set selected customer for loyalty bonus

                                  debugPrint(
                                    'You just selected ${selection.name}',
                                  );

                                  // clearing discount to enable loyalty
                                  orderController.discountPerc.value.text =
                                      '0.0';
                                  cartController.cart.value.discount(0.0);
                                  orderController.discountAmount.value.text =
                                      '0.0';
                                  cartController.cart.value.discountAmount(0.0);

                                  cartController.updateTotal();
                                  orderController.discountAmount.value.text =
                                      cartController.cart.value.discountAmount
                                          .toStringAsFixed(1);
                                },
                              ),
                            ),
                            if (loyaltyController.salesCustomer.value != null)
                              IconButton(
                                onPressed: () {
                                  loyaltyController.salesCustomer(null);
                                  loyaltyController.name.value.clear();
                                },
                                icon: Icon(Icons.remove_circle_outline),
                              ),
                          ],
                        ),
                      )
                    : SizedBox.shrink(),
              ),

              // cart details
              Wrap(
                children: [
                  // cart total section
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 10,
                    children: [
                      Obx(
                        () => Text(
                          '${cartController.cart.value.products.length} item(s)',
                          style: TextStyle(fontSize: 20),
                        ),
                      ),

                      // discount section
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: 10,
                          children: [
                            // discount percentage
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
                                    orderController.discountAmount.value
                                        .clear();
                                  },
                                  enabled: !orderController.processing.value,
                                  controller:
                                      orderController.discountPerc.value,
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      orderController.discountPerc.value.text =
                                          '0.0';
                                    } else if (!value.isNum ||
                                        double.parse(value) < 0) {
                                      orderController.discountPerc.value.text =
                                          '0.0';
                                      return 'Invalid number!';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (value) {
                                    if (_formKey.currentState!.validate()) {
                                      // check if discount percentage is not too high
                                      if (double.parse(value) <= 2) {
                                        cartController.cart.value.discount(
                                          double.parse(value),
                                        );
                                      } else {
                                        orderController
                                                .discountPerc
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value.discount(0.0);
                                        orderController
                                                .discountAmount
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value
                                            .discountAmount(0.0);
                                      }

                                      cartController.updateTotal();
                                      orderController
                                          .discountAmount
                                          .value
                                          .text = cartController
                                          .cart
                                          .value
                                          .discountAmount
                                          .toStringAsFixed(1);
                                    }
                                  },
                                  onTapOutside: (value) {
                                    if (_formKey.currentState!.validate()) {
                                      double tempDisc = double.parse(
                                        orderController.discountPerc.value.text,
                                      );

                                      // check if discount percentage is not too high
                                      if (tempDisc <= 2) {
                                        cartController.cart.value.discount(
                                          tempDisc,
                                        );
                                      } else {
                                        orderController
                                                .discountPerc
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value.discount(0.0);
                                        orderController
                                                .discountAmount
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value
                                            .discountAmount(0.0);
                                      }

                                      cartController.updateTotal();
                                      orderController
                                          .discountAmount
                                          .value
                                          .text = cartController
                                          .cart
                                          .value
                                          .discountAmount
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
                                    orderController.discountAmount.value
                                        .clear();
                                  },
                                  enabled: !orderController.processing.value,
                                  controller:
                                      orderController.discountAmount.value,
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      orderController
                                              .discountAmount
                                              .value
                                              .text =
                                          '0.0';
                                    } else if (!value.isNum ||
                                        double.parse(value) < 0) {
                                      orderController
                                              .discountAmount
                                              .value
                                              .text =
                                          '0.0';
                                      return 'Invalid number!';
                                    }
                                    return null;
                                  },
                                  onFieldSubmitted: (value) {
                                    if (_formKey.currentState!.validate()) {
                                      double discPerc =
                                          ((double.parse(value) /
                                              cartController
                                                  .cart
                                                  .value
                                                  .netTotal
                                                  .value) *
                                          100);

                                      // check if discount percentage is not too high
                                      if (discPerc <= 2) {
                                        orderController
                                            .discountPerc
                                            .value
                                            .text = discPerc.toStringAsFixed(
                                          1,
                                        );
                                        cartController.cart.value.discount(
                                          double.parse(
                                            orderController
                                                .discountPerc
                                                .value
                                                .text,
                                          ),
                                        );
                                      } else {
                                        orderController
                                                .discountPerc
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value.discount(0.0);
                                        orderController
                                                .discountAmount
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value
                                            .discountAmount(0.0);
                                      }
                                      cartController.updateTotal();
                                    }
                                  },
                                  onTapOutside: (value) {
                                    if (_formKey.currentState!.validate()) {
                                      double discPerc =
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
                                          100);

                                      // check if discount percentage is not too high
                                      if (discPerc <= 2) {
                                        orderController
                                            .discountPerc
                                            .value
                                            .text = (discPerc).toStringAsFixed(
                                          1,
                                        );
                                        cartController.cart.value.discount(
                                          double.parse(
                                            orderController
                                                .discountPerc
                                                .value
                                                .text,
                                          ),
                                        );
                                      } else {
                                        orderController
                                                .discountPerc
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value.discount(0.0);
                                        orderController
                                                .discountAmount
                                                .value
                                                .text =
                                            '0.0';
                                        cartController.cart.value
                                            .discountAmount(0.0);
                                      }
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
                      ),

                      // payment amount section (net total)
                      Container(
                        width: 400,
                        height: 70,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => Text(
                            'Rs. ${cartController.cart.value.netTotal.toStringAsFixed(2)} /-  ',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      Obx(
                        () => Text(
                          '(${(cartController.cart.value.grossTotal * 1.13).toStringAsFixed(2)}/-)',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),

                      Divider(indent: 10, endIndent: 10),
                    ],
                  ),

                  Divider(),

                  // remarks and location section
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.start,
                    spacing: 20,
                    children: [
                      // remarks
                      Obx(
                        () => RadioGroup<Remarks>(
                          groupValue: orderController.payment.value,
                          onChanged: (Remarks? value) {
                            orderController.payment(value);
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Remarks', style: TextStyle(fontSize: 18)),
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

                      // location
                      Obx(
                        () => RadioGroup<Type>(
                          groupValue: orderController.type.value,
                          onChanged: (Type? value) {
                            orderController.type(value);
                            switch (value) {
                              case Type.lc:
                                orderController.typeController.value.text =
                                    'lc';
                              case Type.delivery:
                                orderController.typeController.value.text =
                                    'delivery';
                              default:
                                orderController.typeController.value.text =
                                    'store';
                            }
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Location', style: TextStyle(fontSize: 18)),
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
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // bottomsheet for credit information
  displayBottomSheet({required models_cart.Cart cart}) {
    final formKey = GlobalKey<FormState>();
    Rx<TextEditingController> custDetails = TextEditingController().obs;

    sales_order_controller.SalesOrder orderController =
        Get.find<sales_order_controller.SalesOrder>();

    Get.bottomSheet(
      SingleChildScrollView(
        child: Form(
          key: formKey,
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    spacing: 10,
                    children: [
                      Text('Customer detail:', style: TextStyle(fontSize: 20)),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: TextFormField(
                          controller: custDetails.value,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: 'Yonex Jonex',
                            labelText: 'Customer detail (name/phone number)',
                            hintStyle: TextStyle(fontStyle: FontStyle.italic),
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter customer details!';
                            }
                            return null;
                          },
                        ),
                      ),

                      Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              padding: EdgeInsets.symmetric(
                                vertical: 15,
                                horizontal: 30,
                              ),
                            ),
                            onPressed: () {
                              custDetails.value.clear();
                              Get.back();
                            },
                            child: Text(
                              'Cancel',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(
                                vertical: 15,
                                horizontal: 30,
                              ),
                            ),
                            onPressed: () async {
                              if (formKey.currentState!.validate()) {
                                await orderController
                                    .createCreditOrder(
                                      cart: cart,
                                      custDetail: custDetails.value.text,
                                    )
                                    .then((response) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                            'Credit Order saved!',
                                          ),
                                        ),
                                      );
                                      cartController.clearCart();
                                    })
                                    .catchError((e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Error! ${e.toString()}',
                                          ),
                                        ),
                                      );
                                    });

                                Get.back();
                              }
                            },
                            child: Text(
                              'Save',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierColor: Colors.red[50],
      backgroundColor: Colors.transparent,
      isDismissible: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          topLeft: Radius.circular(20),
        ),
      ),
      enableDrag: false, // Disables dragging to dismiss the bottom sheet.
    );
  }
}
