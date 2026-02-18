import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/account.dart' as controller_account;
import '../controllers/loyalty.dart' as controller_loyalty;
import '../misc/enums.dart';
import '../controllers/sales_order.dart' as sales_order_controller;
import '../controllers/cart.dart' as controller_cart;
import '../models/cart.dart';
import '../models/loyalty.dart' as models_loyalty;
import 'components/pop_up_components.dart';

class SalesOrder extends StatefulWidget {
  const SalesOrder({super.key});

  @override
  State<SalesOrder> createState() => _SalesOrderState();
}

class _SalesOrderState extends State<SalesOrder> {
  controller_account.Account account = Get.find<controller_account.Account>();
  sales_order_controller.SalesOrder salesOrder = Get.put(
    sales_order_controller.SalesOrder(),
  );
  controller_cart.Cart cart = Get.put(controller_cart.Cart());
  controller_loyalty.Loyalty loyalty = Get.put(controller_loyalty.Loyalty());

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<sales_order_controller.SalesOrder>();
    Get.delete<controller_cart.Cart>();
    Get.delete<controller_loyalty.Loyalty>();
  }

  @override
  Widget build(BuildContext context) {
    salesOrder.discountPerc.value.text = cart.cart.value.discount
        .toStringAsFixed(2);
    salesOrder.discountAmount.value.text = cart.cart.value.discountAmount
        .toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        title: Text('Checkout'),
        centerTitle: true,
        actions: (cart.cart.value.products.isNotEmpty)
            ? [
                IconButton(
                  onPressed: () {
                    cart.clearCart();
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
            children: [
              // cart summary
              Container(
                width: account.isMobile.value
                    ? null
                    : MediaQuery.sizeOf(context).width * 0.7,
                padding: EdgeInsets.all(20),
                child: Column(
                  spacing: 20,
                  children: [
                    // item summary header
                    Obx(
                      () => Row(
                        spacing: 10,
                        children: [
                          Icon(CupertinoIcons.cart_fill, color: Colors.grey),
                          Text(
                            'ORDER ITEMS (${cart.cart.value.products.length})',
                            style: TextStyle(fontSize: 20, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    // cart items
                    Obx(
                      () => ListView.builder(
                        itemCount: cart.cart.value.products.length,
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
                                          cart
                                              .cart
                                              .value
                                              .products[index]
                                              .name
                                              .capitalizeFirst!,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                          style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'Rs. ${(cart.cart.value.products[index].mrp * cart.cart.value.products[index].qty).toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 20,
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
                                        cart
                                            .cart
                                            .value
                                            .products[index]
                                            .category
                                            .capitalizeFirst!,
                                      ),
                                      Text(
                                        'Rs. ${cart.cart.value.products[index].mrp.toStringAsFixed(2)} / unit',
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
                                            onTap: () => cart.updateCart(
                                              product: cart
                                                  .cart
                                                  .value
                                                  .products[index],
                                            ),
                                            child: Icon(
                                              Icons.add_circle_outline,
                                            ),
                                          ),
                                          Text(
                                            '${cart.cart.value.products[index].qty}',
                                            style: TextStyle(fontSize: 20),
                                          ),
                                          GestureDetector(
                                            onTap: () => cart.updateCart(
                                              product: cart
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
                                            onPressed: () => cart.removeItem(
                                              product: cart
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
                            Icon(CupertinoIcons.ticket, color: Colors.grey),
                            Text(
                              'PAYMENT DETAILS',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        // QR
                        if (!account.userRole.value.customer)
                          IconButton(
                            onPressed: PopUpComponents().showQR,
                            icon: Icon(Icons.qr_code),
                          ),
                      ],
                    ),

                    // loyalty customer selection option
                    if (cart.cart.value.netTotal >= 1100 &&
                        cart.cart.value.discountAmount.value == 0.0 &&
                        !account.userRole.value.customer)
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
                                    textEditingController: loyalty.name.value,
                                    focusNode: loyalty.focusNode,
                                    optionsBuilder:
                                        (TextEditingValue textEditingValue) {
                                          if (textEditingValue.text == '') {
                                            return const Iterable<
                                              models_loyalty.Loyalty
                                            >.empty();
                                          }
                                          return loyalty.allLoyalties.where((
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
                                      loyalty.salesCustomer = selection
                                          .obs; // set selected customer for loyalty bonus

                                      debugPrint(
                                        'You just selected ${selection.name}',
                                      );

                                      // clearing discount to enable loyalty
                                      salesOrder.discountPerc.value.text =
                                          '0.0';
                                      cart.cart.value.discount(0.0);
                                      salesOrder.discountAmount.value.text =
                                          '0.0';
                                      cart.cart.value.discountAmount(0.0);

                                      cart.updateTotal();
                                      salesOrder.discountAmount.value.text =
                                          cart.cart.value.discountAmount
                                              .toStringAsFixed(1);
                                    },
                                  ),
                                ),
                                if (loyalty.salesCustomer.value != null)
                                  IconButton(
                                    onPressed: () {
                                      loyalty.salesCustomer(null);
                                      loyalty.name.value.clear();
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
                                        (cart.cart.value.discount)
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
                                if (account.userRole.value.admin ||
                                    account.userRole.value.staff)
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
                                            style: TextStyle(
                                              color:
                                                  (salesOrder
                                                          .discountPerc
                                                          .value
                                                          .text ==
                                                      '0')
                                                  ? CupertinoColors.white
                                                  : null,
                                            ),
                                          ),
                                          selected:
                                              (salesOrder
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '0'),
                                          onSelected: (v) {
                                            salesOrder.discountPerc.value.text =
                                                '0';
                                            cart.cart.value.discount(0);
                                            cart.updateTotal();
                                            salesOrder
                                                .discountAmount
                                                .value
                                                .text = cart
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
                                            style: TextStyle(
                                              color:
                                                  (salesOrder
                                                          .discountPerc
                                                          .value
                                                          .text ==
                                                      '1.5')
                                                  ? CupertinoColors.white
                                                  : null,
                                            ),
                                          ),
                                          selected:
                                              (salesOrder
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '1.5'),
                                          onSelected: (v) {
                                            // check discount policy
                                            if (cart.checkDiscountPolicy(
                                              perc: 1.5,
                                            )) {
                                              cart.cart.value.discount(1.5);
                                            }
                                            salesOrder.discountPerc.value.text =
                                                '1.5';

                                            cart.updateTotal();
                                            salesOrder
                                                .discountAmount
                                                .value
                                                .text = cart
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
                                            style: TextStyle(
                                              color:
                                                  (salesOrder
                                                          .discountPerc
                                                          .value
                                                          .text ==
                                                      '2')
                                                  ? CupertinoColors.white
                                                  : null,
                                            ),
                                          ),
                                          selected:
                                              (salesOrder
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '2'),
                                          onSelected: (v) {
                                            // check discount policy
                                            if (cart.checkDiscountPolicy(
                                              perc: 2,
                                            )) {
                                              cart.cart.value.discount(2);
                                            }
                                            salesOrder.discountPerc.value.text =
                                                '2';
                                            salesOrder.discountPerc.value.text =
                                                '2';
                                            cart.updateTotal();
                                            salesOrder
                                                .discountAmount
                                                .value
                                                .text = cart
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
                                            style: TextStyle(
                                              color:
                                                  (salesOrder
                                                          .discountPerc
                                                          .value
                                                          .text ==
                                                      '2.5')
                                                  ? CupertinoColors.white
                                                  : null,
                                            ),
                                          ),
                                          selected:
                                              (salesOrder
                                                  .discountPerc
                                                  .value
                                                  .text ==
                                              '2.5'),
                                          onSelected: (v) {
                                            // check discount policy
                                            if (cart.checkDiscountPolicy(
                                              perc: 2.5,
                                            )) {
                                              cart.cart.value.discount(2.5);
                                            }
                                            salesOrder.discountPerc.value.text =
                                                '2.5';
                                            salesOrder.discountPerc.value.text =
                                                '2.5';
                                            cart.updateTotal();
                                            salesOrder
                                                .discountAmount
                                                .value
                                                .text = cart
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
                                        'Rs. ${(cart.cart.value.discountAmount / 1.13).toStringAsFixed(1)}',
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
                                        'Rs. ${(cart.cart.value.netTotal / 1.13).toStringAsFixed(1)}',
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
                                        'Rs. ${(cart.cart.value.netTotal * 0.13).toStringAsFixed(1)}',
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
                                        'Rs. ${cart.cart.value.netTotal.toStringAsFixed(1)}',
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
                              if (account.userRole.value.customer)
                                Container(
                                  padding: EdgeInsets.all(10),
                                  child: Form(
                                    key: salesOrder.customerFormKey,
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
                                            controller:
                                                salesOrder.customerName.value,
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
                                            controller: salesOrder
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
                              if (!account.userRole.value.customer)
                                Card(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    width: 300,
                                    child: RadioGroup<Remarks>(
                                      groupValue: salesOrder.payment.value,
                                      onChanged: (Remarks? value) {
                                        salesOrder.payment(value);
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
                                                  salesOrder.payment.value !=
                                                  Remarks.others,
                                              controller: salesOrder
                                                  .remarksController
                                                  .value,
                                              onTap: () {
                                                salesOrder
                                                    .remarksController
                                                    .value
                                                    .clear();
                                                salesOrder.payment(
                                                  Remarks.others,
                                                );
                                              },
                                              keyboardType: TextInputType.text,
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                      horizontal: 15,
                                                    ),
                                                hintText: 'cash 200',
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

                              // location
                              // if (!account.userRole.value.customer)
                              //   Card(
                              //     child: Container(
                              //       padding: EdgeInsets.all(10),
                              //       width: 300,
                              //       child: RadioGroup<Type>(
                              //         groupValue: salesOrder.type.value,
                              //         onChanged: (Type? value) {
                              //           salesOrder.type(value);
                              //           switch (value) {
                              //             case Type.lc:
                              //               salesOrder
                              //                       .typeController
                              //                       .value
                              //                       .text =
                              //                   'lc';
                              //             case Type.delivery:
                              //               salesOrder
                              //                       .typeController
                              //                       .value
                              //                       .text =
                              //                   'delivery';
                              //             default:
                              //               salesOrder
                              //                       .typeController
                              //                       .value
                              //                       .text =
                              //                   'store';
                              //           }
                              //         },
                              //         child: Column(
                              //           crossAxisAlignment:
                              //               CrossAxisAlignment.start,
                              //           children: [
                              //             Text(
                              //               'LOCATION',
                              //               style: TextStyle(
                              //                 fontSize: 18,
                              //                 fontWeight: FontWeight.w500,
                              //               ),
                              //             ),
                              //             ListTile(
                              //               title: const Text('STORE'),
                              //               leading: Radio<Type>(
                              //                 value: Type.store,
                              //               ),
                              //             ),
                              //             if (account.userRole.value.admin ||
                              //                 account.userRole.value.staff)
                              //               ListTile(
                              //                 title: const Text('DELIVERY'),
                              //                 leading: Radio<Type>(
                              //                   value: Type.delivery,
                              //                 ),
                              //               ),
                              //           ],
                              //         ),
                              //       ),
                              //     ),
                              //   ),

                              // cash return
                              if (salesOrder.payment.value == Remarks.cash)
                                Column(
                                  spacing: 10,
                                  children: [
                                    Row(
                                      // mainAxisAlignment: MainAxisAlignment.end,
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
                                            controller:
                                                cart.customerAmount.value,

                                            keyboardType: TextInputType.number,
                                            textInputAction:
                                                TextInputAction.done,
                                            textAlign: TextAlign.end,
                                            style: TextStyle(
                                              decoration: TextDecoration.none,
                                              // decorationThickness: 0,
                                            ),
                                            decoration: InputDecoration(
                                              // labelText: 'Customer Amount',
                                            ),
                                            onChanged: (value) {
                                              double val = double.parse(value);

                                              cart.returnAmount(
                                                (val -
                                                        (cart
                                                                .cart
                                                                .value
                                                                .netTotal
                                                                .value -
                                                            cart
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
                                          cart.returnAmount.value.toString(),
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
                              salesOrder.processing.value
                                  ? Center(child: CircularProgressIndicator())
                                  : Wrap(
                                      spacing: 10,
                                      children: [
                                        // credit button
                                        if (account.userRole.value.admin ||
                                            account.userRole.value.staff)
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 15,
                                                horizontal: 30,
                                              ),
                                            ),
                                            onPressed: () async {
                                              displayBottomSheet(
                                                cart: cart.cart.value,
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
                                            if (account
                                                .userRole
                                                .value
                                                .customer) {
                                              if (salesOrder
                                                  .customerFormKey
                                                  .currentState!
                                                  .validate()) {
                                                // place customer order
                                                await salesOrder
                                                    .createCreditOrder(
                                                      cart: cart.cart.value,
                                                      custDetail: salesOrder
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

                                                      cart.clearCart();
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
                                              await salesOrder
                                                  .confirmOrder(
                                                    cart: cart.cart.value,
                                                  )
                                                  .then((response) async {
                                                    if (loyalty
                                                                .salesCustomer
                                                                .value !=
                                                            null &&
                                                        cart
                                                                .cart
                                                                .value
                                                                .discountAmount
                                                                .value ==
                                                            0.0) {
                                                      // applying loyalty
                                                      await loyalty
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
                                                    cart.clearCart();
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
                                            account.userRole.value.customer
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
                              if (!account.userRole.value.customer)
                                Text(
                                  (cart.cart.value.grossTotal * 1.13)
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
  displayBottomSheet({required Cart cart}) {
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
                                      this.cart.clearCart();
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
