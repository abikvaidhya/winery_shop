import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/account.dart' as controller_account;
import '../controllers/cart.dart' as controller_cart;
import '../controllers/loyalty.dart' as controller_loyalty;
import '../controllers/sales_order.dart' as sales_order_controller;
import '../misc/custom_theme_data.dart';
import '../misc/enums.dart';
import '../models/cart.dart';
import '../models/loyalty.dart' as models_loyalty;
import 'components/pop_up_components.dart';

class SalesOrder extends StatelessWidget {
  SalesOrder({super.key});

  final controller_account.Account accountController =
      Get.find<controller_account.Account>();

  final sales_order_controller.SalesOrder salesOrderController = Get.put(
    sales_order_controller.SalesOrder(),
  );

  final controller_cart.Cart cartController = Get.put(controller_cart.Cart());

  final controller_loyalty.Loyalty loyaltyController = Get.put(
    controller_loyalty.Loyalty(),
  );

  // @override
  @override
  Widget build(BuildContext context) {
    salesOrderController.discountPerc.value.text = cartController
        .cart
        .value
        .discount
        .toStringAsFixed(2);
    salesOrderController.discountAmount.value.text = cartController
        .cart
        .value
        .discountAmount
        .toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Checkout',
          style: customThemeData(context).textTheme.labelMedium!.copyWith(
            // color: Colors.white70,
          ),
        ),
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
            : null,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Wrap(
            // spacing: 10,
            children: [
              // cart summary
              Container(
                width: accountController.isMobile.value
                    ? null
                    : MediaQuery.sizeOf(context).width - 400,
                padding: EdgeInsets.all(20),
                child: Column(
                  spacing: 20,
                  children: [
                    // item summary header
                    Obx(
                      () => Row(
                        spacing: 10,
                        children: [
                          Icon(CupertinoIcons.cart_fill),
                          Text(
                            'ORDER ITEMS (${cartController.cart.value.products.length})',
                            style: customThemeData(
                              context,
                            ).textTheme.labelMedium!,
                            // .copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    // cart items
                    Obx(
                      () => ListView.builder(
                        itemCount: cartController.cart.value.products.length,
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            margin: EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                spacing: 10,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          cartController
                                              .cart
                                              .value
                                              .products[index]
                                              .name
                                              .capitalizeFirst!,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: customThemeData(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        'Rs. ${(cartController.cart.value.products[index].mrp * cartController.cart.value.products[index].qty).toStringAsFixed(2)}',
                                        style: customThemeData(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        cartController
                                            .cart
                                            .value
                                            .products[index]
                                            .category
                                            .capitalizeFirst!,
                                      ),
                                      Text(
                                        'Rs. ${cartController.cart.value.products[index].mrp.toStringAsFixed(2)} / unit',
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    spacing: 20,
                                    children: [
                                      // bulk section
                                      // Row(
                                      //   // mainAxisAlignment: MainAxisAlignment.end,
                                      //   spacing: 5,
                                      //   children: [
                                      //     GestureDetector(
                                      //       onTap: () => cart.updateCart(
                                      //         product:
                                      //         cart.cart.value.products[index],
                                      //       ),
                                      //       child: Icon(Icons.add_circle_outline),
                                      //     ),
                                      //     Text(
                                      //       '${cart.cart.value.products[index].qty}',
                                      //       style: TextStyle(fontSize: 20),
                                      //     ),
                                      //     GestureDetector(
                                      //       onTap: () => cart.updateCart(
                                      //         product:
                                      //         cart.cart.value.products[index],
                                      //         add: false,
                                      //       ),
                                      //       child: Icon(
                                      //         Icons.remove_circle_outline,
                                      //       ),
                                      //     ),
                                      //   ],
                                      // ),

                                      // per unit qty section
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        spacing: 5,
                                        children: [
                                          GestureDetector(
                                            onTap: () =>
                                                cartController.updateCart(
                                                  product: cartController
                                                      .cart
                                                      .value
                                                      .products[index],
                                                ),
                                            child: Icon(
                                              Icons.add_circle_outline,
                                            ),
                                          ),
                                          Text(
                                            '${cartController.cart.value.products[index].qty}',
                                            style: customThemeData(
                                              context,
                                            ).textTheme.labelMedium,
                                          ),
                                          GestureDetector(
                                            onTap: () =>
                                                cartController.updateCart(
                                                  product: cartController
                                                      .cart
                                                      .value
                                                      .products[index],
                                                  add: false,
                                                ),
                                            child: Icon(
                                              Icons.remove_circle_outline,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () =>
                                                cartController.removeItem(
                                                  product: cartController
                                                      .cart
                                                      .value
                                                      .products[index],
                                                ),
                                            icon: Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // payment detail header
              Container(
                width: 400,
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  spacing: 20,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          spacing: 10,
                          children: [
                            Icon(CupertinoIcons.ticket),
                            Text(
                              'PAYMENT DETAILS',
                              style: customThemeData(
                                context,
                              ).textTheme.labelMedium,
                            ),
                          ],
                        ),

                        // QR
                        if (!accountController.userRole.value.customer)
                          IconButton(
                            onPressed: PopUpComponents().showQR,
                            icon: Icon(Icons.qr_code),
                          ),
                      ],
                    ),

                    // loyalty customer selection option
                    if (cartController.cart.value.netTotal >= 1100 &&
                        cartController.cart.value.discountAmount.value == 0.0 &&
                        !accountController.userRole.value.customer)
                      Obx(
                        () => Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              // border: Border.all(color: Colors.brown),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 7,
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
                                      loyaltyController
                                          .salesCustomer = selection
                                          .obs; // set selected customer for loyalty bonus

                                      debugPrint(
                                        'You just selected ${selection.name}',
                                      );

                                      // clearing discount to enable loyalty
                                      salesOrderController
                                              .discountPerc
                                              .value
                                              .text =
                                          '0.0';
                                      cartController.cart.value.discount(0.0);
                                      salesOrderController
                                              .discountAmount
                                              .value
                                              .text =
                                          '0.0';
                                      cartController.cart.value.discountAmount(
                                        0.0,
                                      );

                                      cartController.updateTotal();
                                      salesOrderController
                                          .discountAmount
                                          .value
                                          .text = cartController
                                          .cart
                                          .value
                                          .discountAmount
                                          .toStringAsFixed(1);
                                    },
                                  ),
                                ),
                                if (loyaltyController.salesCustomer.value !=
                                    null)
                                  IconButton(
                                    onPressed: () {
                                      loyaltyController.salesCustomer(null);
                                      loyaltyController.name.value.clear();
                                    },
                                    icon: Icon(Icons.remove_circle_outline),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // cart total section
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Container(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: 10,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 20,
                              runSpacing: 20,
                              children: [
                                // discount percentage
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Discount (%)',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        // fontSize: 36,
                                        // fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Obx(
                                      () => Text(
                                        (cartController.cart.value.discount)
                                            .toStringAsFixed(1),
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          // fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (accountController.userRole.value.admin ||
                                    accountController.userRole.value.staff)
                                  Obx(
                                    () => Wrap(
                                      spacing: 10,
                                      children: [
                                        ChoiceChip(
                                          elevation: 5,
                                          pressElevation: 10,
                                          selectedColor: Colors.brown.shade400,
                                          checkmarkColor: CupertinoColors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          label: Text(
                                            '0%',
                                            style: customThemeData(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                  color:
                                                      (salesOrderController
                                                              .discountPerc
                                                              .value
                                                              .text ==
                                                          '0')
                                                      ? CupertinoColors.white
                                                      : null,
                                                ),
                                          ),
                                          selected:
                                              (salesOrderController
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '0'),
                                          onSelected: (v) {
                                            salesOrderController
                                                    .discountPerc
                                                    .value
                                                    .text =
                                                '0';
                                            cartController.cart.value.discount(
                                              0,
                                            );
                                            cartController.updateTotal();
                                            salesOrderController
                                                .discountAmount
                                                .value
                                                .text = cartController
                                                .cart
                                                .value
                                                .discountAmount
                                                .toStringAsFixed(1);
                                            // setState(() {});
                                          },
                                        ),

                                        ChoiceChip(
                                          elevation: 5,
                                          pressElevation: 10,
                                          selectedColor: Colors.brown.shade400,
                                          checkmarkColor: CupertinoColors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          label: Text(
                                            '1.5%',
                                            style: customThemeData(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                  color:
                                                      (salesOrderController
                                                              .discountPerc
                                                              .value
                                                              .text ==
                                                          '1.5')
                                                      ? CupertinoColors.white
                                                      : null,
                                                ),
                                          ),
                                          selected:
                                              (salesOrderController
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '1.5'),
                                          onSelected: (v) {
                                            // check discount policy
                                            if (cartController
                                                .checkDiscountPolicy(
                                                  perc: 1.5,
                                                )) {
                                              cartController.cart.value
                                                  .discount(1.5);
                                            }
                                            salesOrderController
                                                    .discountPerc
                                                    .value
                                                    .text =
                                                '1.5';

                                            cartController.updateTotal();
                                            salesOrderController
                                                .discountAmount
                                                .value
                                                .text = cartController
                                                .cart
                                                .value
                                                .discountAmount
                                                .toStringAsFixed(1);
                                          },
                                        ),

                                        ChoiceChip(
                                          elevation: 5,
                                          pressElevation: 10,
                                          selectedColor: Colors.brown.shade400,
                                          checkmarkColor: CupertinoColors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          label: Text(
                                            '2%',
                                            style: customThemeData(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                  color:
                                                      (salesOrderController
                                                              .discountPerc
                                                              .value
                                                              .text ==
                                                          '2')
                                                      ? CupertinoColors.white
                                                      : null,
                                                ),
                                          ),
                                          selected:
                                              (salesOrderController
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '2'),
                                          onSelected: (v) {
                                            // check discount policy
                                            if (cartController
                                                .checkDiscountPolicy(perc: 2)) {
                                              cartController.cart.value
                                                  .discount(2);
                                            }
                                            salesOrderController
                                                    .discountPerc
                                                    .value
                                                    .text =
                                                '2';
                                            salesOrderController
                                                    .discountPerc
                                                    .value
                                                    .text =
                                                '2';
                                            cartController.updateTotal();
                                            salesOrderController
                                                .discountAmount
                                                .value
                                                .text = cartController
                                                .cart
                                                .value
                                                .discountAmount
                                                .toStringAsFixed(1);
                                          },
                                        ),

                                        ChoiceChip(
                                          elevation: 5,
                                          pressElevation: 10,
                                          selectedColor: Colors.brown.shade400,
                                          checkmarkColor: CupertinoColors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          label: Text(
                                            '2.5%',
                                            style: customThemeData(context)
                                                .textTheme
                                                .bodyMedium!
                                                .copyWith(
                                                  color:
                                                      (salesOrderController
                                                              .discountPerc
                                                              .value
                                                              .text ==
                                                          '2.5')
                                                      ? CupertinoColors.white
                                                      : null,
                                                ),
                                          ),
                                          selected:
                                              (salesOrderController
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '2.5'),
                                          onSelected: (v) {
                                            // check discount policy
                                            if (cartController
                                                .checkDiscountPolicy(
                                                  perc: 2.5,
                                                )) {
                                              cartController.cart.value
                                                  .discount(2.5);
                                            }
                                            salesOrderController
                                                    .discountPerc
                                                    .value
                                                    .text =
                                                '2.5';
                                            salesOrderController
                                                    .discountPerc
                                                    .value
                                                    .text =
                                                '2.5';
                                            cartController.updateTotal();
                                            salesOrderController
                                                .discountAmount
                                                .value
                                                .text = cartController
                                                .cart
                                                .value
                                                .discountAmount
                                                .toStringAsFixed(1);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                // discount amount
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Discount Amount',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        // fontSize: 36,
                                        // fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Obx(
                                      () => Text(
                                        'Rs. ${(cartController.cart.value.discountAmount / 1.13).toStringAsFixed(1)}',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          // fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // gross amount
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Sub Total',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        // fontSize: 36,
                                        // fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Obx(
                                      () => Text(
                                        'Rs. ${(cartController.cart.value.netTotal / 1.13).toStringAsFixed(1)}',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          // fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // VAT amount
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'VAT (13%)',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        // fontSize: 36,
                                        // fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Obx(
                                      () => Text(
                                        'Rs. ${(cartController.cart.value.netTotal * 0.13).toStringAsFixed(1)}',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          // fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // payment amount section (net total)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Total Amount',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        // fontSize: 36,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Obx(
                                      () => Text(
                                        'Rs. ${cartController.cart.value.netTotal.toStringAsFixed(1)}',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // remarks and location or customer details
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Container(
                        padding: EdgeInsets.all(20),
                        child: Obx(
                          () => Column(
                            spacing: 20,
                            children: [
                              // customer details
                              if (accountController.userRole.value.customer)
                                Container(
                                  padding: EdgeInsets.all(10),
                                  child: Form(
                                    key: salesOrderController.customerFormKey,
                                    child: Column(
                                      spacing: 20,
                                      children: [
                                        Text(
                                          'Customer Details',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Container(
                                          width: 300,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              width: 1,
                                              color: Colors.brown.shade200,
                                            ),
                                          ),
                                          child: TextFormField(
                                            controller: salesOrderController
                                                .customerName
                                                .value,
                                            keyboardType: TextInputType.name,
                                            decoration: const InputDecoration(
                                              labelText: 'Full Name',
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter your full name!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              width: 1,
                                              color: Colors.brown.shade200,
                                            ),
                                          ),
                                          child: TextFormField(
                                            controller: salesOrderController
                                                .customerContact
                                                .value,
                                            keyboardType: TextInputType.phone,
                                            decoration: const InputDecoration(
                                              labelText: 'Contact No.',
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter your contact number!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              // remarks
                              if (!accountController.userRole.value.customer)
                                Card(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    width: 300,
                                    child: RadioGroup<Remarks>(
                                      groupValue:
                                          salesOrderController.payment.value,
                                      onChanged: (Remarks? value) {
                                        salesOrderController.payment(value);
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'REMARKS',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          ListTile(
                                            title: const Text('CASH'),
                                            leading: Radio<Remarks>(
                                              value: Remarks.cash,
                                            ),
                                          ),
                                          ListTile(
                                            title: const Text('FONEPAY'),
                                            leading: Radio<Remarks>(
                                              value: Remarks.fonepay,
                                            ),
                                          ),
                                          ListTile(
                                            title: TextFormField(
                                              maxLength: 15,
                                              readOnly:
                                                  salesOrderController
                                                      .payment
                                                      .value !=
                                                  Remarks.others,
                                              controller: salesOrderController
                                                  .remarksController
                                                  .value,
                                              onTap: () {
                                                salesOrderController
                                                    .remarksController
                                                    .value
                                                    .clear();
                                                salesOrderController.payment(
                                                  Remarks.others,
                                                );
                                              },
                                              keyboardType: TextInputType.text,
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                      horizontal: 15,
                                                    ),
                                                hintText: 'cash amount only!',
                                                hintStyle: TextStyle(
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                            ),
                                            leading: Radio<Remarks>(
                                              value: Remarks.others,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                              // cash return
                              if (salesOrderController.payment.value ==
                                      Remarks.cash &&
                                  !accountController.userRole.value.customer)
                                Column(
                                  spacing: 10,
                                  children: [
                                    Row(
                                      spacing: 10,
                                      children: [
                                        Text(
                                          'Customer Amount:',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Expanded(
                                          child: TextFormField(
                                            controller: cartController
                                                .customerAmount
                                                .value,

                                            keyboardType: TextInputType.number,
                                            textInputAction:
                                                TextInputAction.done,
                                            textAlign: TextAlign.end,
                                            style: TextStyle(
                                              decoration: TextDecoration.none,
                                            ),
                                            decoration: InputDecoration(),
                                            onChanged: (value) {
                                              double val = double.parse(value);

                                              cartController.returnAmount(
                                                (val -
                                                        (cartController
                                                                .cart
                                                                .value
                                                                .netTotal
                                                                .value -
                                                            cartController
                                                                .cart
                                                                .value
                                                                .discountAmount
                                                                .value))
                                                    .toInt(),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),

                                    Row(
                                      spacing: 10,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Return Amount:',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          cartController.returnAmount.value
                                              .toString(),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                              // action buttons
                              salesOrderController.processing.value
                                  ? Center(child: CircularProgressIndicator())
                                  : Wrap(
                                      spacing: 10,
                                      children: [
                                        // credit button
                                        if (accountController
                                                .userRole
                                                .value
                                                .admin ||
                                            accountController
                                                .userRole
                                                .value
                                                .staff)
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 15,
                                                horizontal: 30,
                                              ),
                                            ),
                                            onPressed: () async {
                                              displayBottomSheet(
                                                context,
                                                cart: cartController.cart.value,
                                              );
                                            },
                                            child: Text(
                                              'CREDIT',
                                              style: TextStyle(
                                                fontSize: 18,
                                                color: Colors.brown,
                                              ),
                                            ),
                                          ),

                                        // order confirmation button
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.brown,
                                            padding: EdgeInsets.symmetric(
                                              vertical: 15,
                                              horizontal: 30,
                                            ),
                                          ),
                                          onPressed: () async {
                                            if (accountController
                                                .userRole
                                                .value
                                                .customer) {
                                              if (salesOrderController
                                                  .customerFormKey
                                                  .currentState!
                                                  .validate()) {
                                                // place customer order
                                                await salesOrderController
                                                    .createCreditOrder(
                                                      cart: cartController
                                                          .cart
                                                          .value,
                                                      custDetail:
                                                          salesOrderController
                                                              .customerName
                                                              .value
                                                              .text,
                                                      isCustomer: true,
                                                    )
                                                    .then((response) async {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: const Text(
                                                            'Yay! Order Placed!',
                                                          ),
                                                        ),
                                                      );

                                                      cartController
                                                          .clearCart();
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
                                              }
                                            } else {
                                              // place sales order
                                              await salesOrderController
                                                  .confirmOrder(
                                                    cart: cartController
                                                        .cart
                                                        .value,
                                                  )
                                                  .then((response) async {
                                                    if (loyaltyController
                                                                .salesCustomer
                                                                .value !=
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
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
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
                                            }
                                          },
                                          child: Text(
                                            accountController
                                                    .userRole
                                                    .value
                                                    .customer
                                                ? 'CONFIRM'
                                                : 'COMPLETE',
                                            style: TextStyle(
                                              fontSize: 18,
                                              color: CupertinoColors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                              if (!accountController.userRole.value.customer)
                                Text(
                                  (cartController.cart.value.grossTotal * 1.13)
                                      .toStringAsFixed(1),
                                  style: TextStyle(fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // bottomsheet for credit information
  displayBottomSheet(BuildContext context, {required Cart cart}) {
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
                        child: Obx(
                          () => TextFormField(
                            keyboardType: TextInputType.name,
                            controller: custDetails.value,
                            textInputAction: TextInputAction.next,
                            // enabled: true,
                            // readOnly: false,
                            autofocus: true,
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
                                // create credit sales order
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
                                      this.cartController.clearCart();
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
