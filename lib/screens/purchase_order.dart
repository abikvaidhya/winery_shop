import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/account.dart';
import 'package:winery_shop/controllers/inventory.dart';
import 'package:winery_shop/models/purchase_order.dart';
import 'package:winery_shop/screens/components/loading_animations.dart';
import '../models/dealer.dart';
import '../models/purchase_order.dart' as model_purchase_order;
import '../controllers/purchase_order.dart' as controller_purchase_order;
import '../controllers/dealer.dart' as controller_dealer;
import '../screens/home.dart';

class PurchaseOrder extends StatefulWidget {
  const PurchaseOrder({
    super.key,
    this.purchaseOrder,
    // this.isPods = false,
    // this.isSnacks = false,
    this.isLamachour = false,
    this.isReturn = false,
  });

  final bool
      // isPods, isSnacks,
      isLamachour,
      isReturn;
  final model_purchase_order.PurchaseOrder? purchaseOrder;

  @override
  State<PurchaseOrder> createState() => _PurchaseOrderState();
}

class _PurchaseOrderState extends State<PurchaseOrder> {
  final _formKey = GlobalKey<FormState>();
  controller_purchase_order.PurchaseOrder purchaseOrder = Get.put(
    controller_purchase_order.PurchaseOrder(),
  );
  Inventory inventory = Get.find<Inventory>();
  Account account = Get.find<Account>();
  controller_dealer.Dealer dealer = Get.put(controller_dealer.Dealer());

  bool isWO = false;

  @override
  void initState() {
    super.initState();

    if (widget.purchaseOrder == null || widget.isReturn) {
      initialize();
    } else {
      debugPrint('>> bill number: ${widget.purchaseOrder!.billNumber}');
      purchaseOrder.purchaseOrder.value.billNumber =
          (widget.purchaseOrder!.billNumber);
      purchaseOrder.bill.value.text =
          purchaseOrder.purchaseOrder.value.billNumber;

      purchaseOrder.purchaseOrder.value.dealer = (widget.purchaseOrder!.dealer);

      purchaseOrder.purchaseOrder.value.cheque = (widget.purchaseOrder!.cheque);
      purchaseOrder.cheque.value.text =
          purchaseOrder.purchaseOrder.value.cheque;
      purchaseOrder.purchaseOrder.value.chequed = widget.purchaseOrder!.chequed;
      purchaseOrder.purchaseOrder.value.paid = widget.purchaseOrder!.paid;

      purchaseOrder.purchaseOrder.value.items = (widget.purchaseOrder!.items);

      purchaseOrder.purchaseOrder.value.netTotal =
          (widget.purchaseOrder!.netTotal);
      purchaseOrder.netTotal.value.text = purchaseOrder
          .purchaseOrder
          .value
          .netTotal
          .toStringAsFixed(2);

      purchaseOrder.purchaseOrder.value.vat = (widget.purchaseOrder!.vat);
      purchaseOrder.vatAmount.value.text = purchaseOrder.purchaseOrder.value.vat
          .toStringAsFixed(2);

      purchaseOrder.purchaseOrder.value.grossTotal =
          (widget.purchaseOrder!.grossTotal);
      purchaseOrder.grossTotal.value.text = purchaseOrder
          .purchaseOrder
          .value
          .grossTotal
          .toStringAsFixed(2);

      purchaseOrder.purchaseOrder.value.discount =
          (widget.purchaseOrder!.discount);
      purchaseOrder.totalDiscount.value.text = purchaseOrder
          .purchaseOrder
          .value
          .discountAmount
          .toStringAsFixed(2);

      purchaseOrder.purchaseOrder.value.discountAmount =
          (widget.purchaseOrder!.discountAmount);
      purchaseOrder.totalDiscountAmount.value.text = purchaseOrder
          .purchaseOrder
          .value
          .discountAmount
          .toStringAsFixed(2);
    }
  }

  initialize() async {
    await dealer.getDealers();
    inventory.selectedDealer = null.obs;
    await inventory.fetchProducts();

    inventory.searchController.value.clear();
  }

  @override
  void dispose() {
    super.dispose();
    inventory.selectedDealer = null.obs;
    Get.delete<controller_purchase_order.PurchaseOrder>();
    Get.delete<controller_dealer.Dealer>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade100,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: Obx(
                  () => Row(
                    children: [
                      // header
                      if (!widget.isLamachour)
                        Expanded(
                          flex: 2,
                          child: Card(
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            margin: EdgeInsets.all(10),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 20,
                                children: [
                                  // vendor
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: Get.back,
                                        icon: Icon(CupertinoIcons.back),
                                      ),
                                      if (account.isMobile.value)
                                        IconButton(
                                          onPressed: Get.back,
                                          icon: Icon(CupertinoIcons.back),
                                        ),
                                      Expanded(
                                        child: Container(
                                          padding: widget.purchaseOrder == null
                                              ? null
                                              : EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                ),
                                          decoration:
                                              widget.purchaseOrder == null
                                              ? BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  border: Border.all(
                                                    color: Colors.brown,
                                                  ),
                                                )
                                              : null,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              (widget.purchaseOrder == null)
                                                  ? DropdownButtonHideUnderline(
                                                      child: Obx(
                                                        () => DropdownButton(
                                                          focusColor: Colors
                                                              .transparent,
                                                          value:
                                                              purchaseOrder
                                                                  .purchaseOrder
                                                                  .value
                                                                  .dealer
                                                                  .isEmpty
                                                              ? null
                                                              : purchaseOrder
                                                                    .purchaseOrder
                                                                    .value
                                                                    .dealer,
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                horizontal: 15,
                                                              ),
                                                          isExpanded: true,
                                                          hint: Text(
                                                            'Select vendor',
                                                            style: TextStyle(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                            ),
                                                          ),
                                                          icon: const Icon(
                                                            Icons
                                                                .keyboard_arrow_down,
                                                          ),
                                                          items: dealer
                                                              .filteredDealers
                                                              .map((
                                                                Dealer dealer,
                                                              ) {
                                                                return DropdownMenuItem(
                                                                  value: dealer
                                                                      .name,
                                                                  child: Text(
                                                                    dealer.name,
                                                                  ),
                                                                );
                                                              })
                                                              .toList(),
                                                          onChanged: (String? newValue) async {
                                                            purchaseOrder
                                                                .purchaseOrder
                                                                .value = model_purchase_order.PurchaseOrder(
                                                              netTotal: 0.0,
                                                              grossTotal: 0.0,
                                                              discount: 0.0,
                                                              discountAmount:
                                                                  0.0,
                                                              vat: 0.0,
                                                              roundOff: 0.0,
                                                              billNumber: '',
                                                              dealer: '',
                                                              items:
                                                                  <
                                                                    model_purchase_order.PurchaseOrderProduct
                                                                  >[],
                                                              cheque: '',
                                                              createdAt:
                                                                  DateTime.now(),
                                                              paid: false,
                                                              paymentDate:
                                                                  DateTime.now(),
                                                              chequed: false,
                                                            );

                                                            purchaseOrder
                                                                    .purchaseOrder
                                                                    .value
                                                                    .dealer =
                                                                newValue!;
                                                            debugPrint(
                                                              '>> selected vendor: ${purchaseOrder.purchaseOrder.value.dealer}',
                                                            );

                                                            purchaseOrder
                                                                .purchaseOrder
                                                                .refresh();

                                                            inventory
                                                                .selectedDealer = dealer
                                                                .filteredDealers
                                                                .firstWhere(
                                                                  (d) =>
                                                                      d.name
                                                                          .toLowerCase() ==
                                                                      purchaseOrder
                                                                          .purchaseOrder
                                                                          .value
                                                                          .dealer
                                                                          .toLowerCase(),
                                                                )
                                                                .obs;

                                                            await inventory
                                                                .fetchProducts();

                                                            // set WO value for the selected dealer
                                                            isWO =
                                                                inventory
                                                                        .selectedDealer
                                                                        .value!
                                                                        .type ==
                                                                    'pods' ||
                                                                inventory
                                                                        .selectedDealer
                                                                        .value!
                                                                        .type ==
                                                                    'snacks';
                                                          },
                                                        ),
                                                      ),
                                                    )
                                                  : Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          purchaseOrder
                                                              .purchaseOrder
                                                              .value
                                                              .dealer,
                                                          style: TextStyle(
                                                            fontSize: 22,
                                                          ),
                                                        ),
                                                        if (!purchaseOrder
                                                            .purchaseOrder
                                                            .value
                                                            .paid)
                                                          (purchaseOrder
                                                                  .processing
                                                                  .value)
                                                              ? ReportChipsShimmer()
                                                              : Row(
                                                                  children: [
                                                                    Checkbox(
                                                                      value: purchaseOrder
                                                                          .purchaseOrder
                                                                          .value
                                                                          .chequed,
                                                                      onChanged:
                                                                          (
                                                                            bool?
                                                                            value,
                                                                          ) async {
                                                                            debugPrint(
                                                                              '>> changing purchase order chequed status to $value ',
                                                                            );
                                                                            await purchaseOrder
                                                                                .updatePurchaseOrderStatus(
                                                                                  status:
                                                                                      value ??
                                                                                      false,
                                                                                )
                                                                                .then(
                                                                                  (
                                                                                    e,
                                                                                  ) {
                                                                                    ScaffoldMessenger.of(
                                                                                      context,
                                                                                    ).showSnackBar(
                                                                                      SnackBar(
                                                                                        content: Text(
                                                                                          'Order summary updated!',
                                                                                        ),
                                                                                      ),
                                                                                    );
                                                                                  },
                                                                                )
                                                                                .catchError((e) {
                                                                                  ScaffoldMessenger.of(
                                                                                    context,
                                                                                  ).showSnackBar(
                                                                                    SnackBar(
                                                                                      content: const Text(
                                                                                        'Error updating summary!',
                                                                                      ),
                                                                                    ),
                                                                                  );
                                                                                });
                                                                          },
                                                                    ),
                                                                    Text(
                                                                      'Cheque submitted',
                                                                    ),
                                                                  ],
                                                                ),
                                                        if (widget
                                                            .purchaseOrder!
                                                            .paid)
                                                          Row(
                                                            spacing: 10,
                                                            children: [
                                                              Icon(
                                                                Icons.done_all,
                                                                color: Colors
                                                                    .green,
                                                              ),
                                                              Text(
                                                                'Paid',
                                                                style: TextStyle(
                                                                  fontSize: 22,
                                                                  color: Colors
                                                                      .green,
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
                                    ],
                                  ),

                                  // product detail labels
                                  if (purchaseOrder
                                      .purchaseOrder
                                      .value
                                      .dealer
                                      .isNotEmpty)
                                    Column(
                                      spacing: 10,
                                      children: [
                                        Row(
                                          children: [
                                            // SizedBox(width: 40),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                'PRODUCT NAME (${purchaseOrder.purchaseOrder.value.items.length})',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 18,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'COST',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 18,
                                                ),
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'QTY (${purchaseOrder.totalQuantity.value})',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 18,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'BULK',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 18,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'TOTAL',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 18,
                                                ),
                                                textAlign: TextAlign.end,
                                              ),
                                            ),
                                            // SizedBox(width: 40),
                                          ],
                                        ),
                                        Divider(thickness: 1),
                                      ],
                                    ),

                                  // purchase order items
                                  if (purchaseOrder
                                      .purchaseOrder
                                      .value
                                      .dealer
                                      .isNotEmpty)
                                    Expanded(
                                      child: Obx(
                                        () => ListView.separated(
                                          itemCount:
                                              widget.purchaseOrder == null
                                              ? inventory.filteredList.length
                                              : purchaseOrder
                                                    .purchaseOrder
                                                    .value
                                                    .items
                                                    .length,
                                          shrinkWrap: true,
                                          physics:
                                              AlwaysScrollableScrollPhysics(),
                                          itemBuilder: (BuildContext context, int index) {
                                            if (widget.purchaseOrder == null) {
                                              int idx = purchaseOrder
                                                  .purchaseOrder
                                                  .value
                                                  .items
                                                  .indexWhere(
                                                    (e) =>
                                                        e.name.value ==
                                                        inventory
                                                            .filteredList[index]
                                                            .name,
                                                  );

                                              return Obx(
                                                () => Row(
                                                  children: [
                                                    // item name
                                                    Expanded(
                                                      flex: 2,
                                                      child: Text(
                                                        inventory
                                                            .filteredList[index]
                                                            .name,
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),

                                                    // rate
                                                    Expanded(
                                                      child: Text(
                                                        inventory
                                                            .filteredList[index]
                                                            .retailPrice
                                                            .toStringAsFixed(2),
                                                        textAlign:
                                                            TextAlign.start,
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                        ),
                                                      ),
                                                    ),

                                                    // qty section
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          // add qty
                                                          IconButton(
                                                            onPressed: () {
                                                              if (idx == -1) {
                                                                PurchaseOrderProduct
                                                                product = PurchaseOrderProduct(
                                                                  name: inventory
                                                                      .filteredList[index]
                                                                      .name
                                                                      .obs,
                                                                  qty: 1.obs,
                                                                  stock: inventory
                                                                      .filteredList[index]
                                                                      .stock
                                                                      .obs,
                                                                  rate: inventory
                                                                      .filteredList[index]
                                                                      .retailPrice
                                                                      .obs,
                                                                  discount:
                                                                      0.0.obs,
                                                                  total: inventory
                                                                      .filteredList[index]
                                                                      .retailPrice
                                                                      .obs,
                                                                  bulk: inventory
                                                                      .filteredList[index]
                                                                      .unitConversion
                                                                      .obs,
                                                                );

                                                                purchaseOrder
                                                                    .purchaseOrder
                                                                    .value
                                                                    .items
                                                                    .add(
                                                                      product,
                                                                    );
                                                              } else {
                                                                purchaseOrder
                                                                    .purchaseOrder
                                                                    .value
                                                                    .items[idx]
                                                                    .qty++;
                                                                purchaseOrder
                                                                    .purchaseOrder
                                                                    .value
                                                                    .items[idx]
                                                                    .total
                                                                    .value += inventory
                                                                    .filteredList[index]
                                                                    .retailPrice;
                                                              }

                                                              purchaseOrder
                                                                  .purchaseOrder
                                                                  .refresh();

                                                              purchaseOrder
                                                                  .calculateSummary(
                                                                    wo: isWO,
                                                                  );
                                                            },
                                                            icon: Icon(
                                                              CupertinoIcons
                                                                  .add_circled,
                                                            ),
                                                          ),

                                                          // qty
                                                          Expanded(
                                                            child: Text(
                                                              idx >= 0
                                                                  ? purchaseOrder
                                                                        .purchaseOrder
                                                                        .value
                                                                        .items[idx]
                                                                        .qty
                                                                        .value
                                                                        .toString()
                                                                  : '0',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                fontSize: 18,
                                                              ),
                                                            ),
                                                          ),

                                                          // decrease qty
                                                          IconButton(
                                                            onPressed: () {
                                                              if (idx > -1) {
                                                                if (purchaseOrder
                                                                        .purchaseOrder
                                                                        .value
                                                                        .items[idx]
                                                                        .qty
                                                                        .value >
                                                                    1) {
                                                                  purchaseOrder
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items[idx]
                                                                      .qty--;
                                                                  purchaseOrder
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items[idx]
                                                                      .total
                                                                      .value -= inventory
                                                                      .filteredList[index]
                                                                      .retailPrice;
                                                                } else {
                                                                  purchaseOrder
                                                                      .totalQuantity
                                                                      .value--;

                                                                  purchaseOrder
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items
                                                                      .remove(
                                                                        purchaseOrder
                                                                            .purchaseOrder
                                                                            .value
                                                                            .items[idx],
                                                                      );
                                                                }

                                                                purchaseOrder
                                                                    .purchaseOrder
                                                                    .refresh();

                                                                purchaseOrder
                                                                    .calculateSummary(
                                                                      wo: isWO,
                                                                    );
                                                              }
                                                            },
                                                            icon: Icon(
                                                              CupertinoIcons
                                                                  .minus_circle,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    // bulk qty section
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          // increase bulk qty
                                                          IconButton(
                                                            onPressed: () {
                                                              debugPrint(
                                                                inventory
                                                                    .filteredList[index]
                                                                    .unitConversion
                                                                    .toString(),
                                                              );
                                                              if (inventory
                                                                      .filteredList[index]
                                                                      .unitConversion >
                                                                  1) {
                                                                if (idx == -1) {
                                                                  PurchaseOrderProduct
                                                                  product = PurchaseOrderProduct(
                                                                    name: inventory
                                                                        .filteredList[index]
                                                                        .name
                                                                        .obs,
                                                                    qty: inventory
                                                                        .filteredList[index]
                                                                        .unitConversion
                                                                        .toInt()
                                                                        .obs,
                                                                    stock: inventory
                                                                        .filteredList[index]
                                                                        .stock
                                                                        .obs,
                                                                    rate: inventory
                                                                        .filteredList[index]
                                                                        .retailPrice
                                                                        .obs,
                                                                    discount:
                                                                        0.0.obs,
                                                                    total:
                                                                        (inventory.filteredList[index].retailPrice *
                                                                                inventory.filteredList[index].qty)
                                                                            .obs,
                                                                    bulk: inventory
                                                                        .filteredList[index]
                                                                        .unitConversion
                                                                        .obs,
                                                                  );

                                                                  purchaseOrder
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items
                                                                      .add(
                                                                        product,
                                                                      );
                                                                } else {
                                                                  purchaseOrder
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items[idx]
                                                                      .qty += inventory
                                                                      .filteredList[index]
                                                                      .unitConversion;
                                                                }
                                                                purchaseOrder
                                                                    .purchaseOrder
                                                                    .refresh();

                                                                purchaseOrder
                                                                    .calculateSummary(
                                                                      wo: isWO,
                                                                    );
                                                              }
                                                            },
                                                            icon: Icon(
                                                              CupertinoIcons
                                                                  .add_circled,
                                                            ),
                                                          ),

                                                          // bulk qty
                                                          Expanded(
                                                            child: Text(
                                                              inventory
                                                                  .filteredList[index]
                                                                  .unitConversion
                                                                  .toString(),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                fontSize: 18,
                                                              ),
                                                            ),
                                                          ),

                                                          // decrease qty
                                                          IconButton(
                                                            onPressed: () {
                                                              if (inventory
                                                                      .filteredList[index]
                                                                      .unitConversion >
                                                                  1) {
                                                                if (idx > -1) {
                                                                  if (purchaseOrder
                                                                          .purchaseOrder
                                                                          .value
                                                                          .items[idx]
                                                                          .qty
                                                                          .value >=
                                                                      inventory
                                                                          .filteredList[index]
                                                                          .unitConversion) {
                                                                    purchaseOrder
                                                                        .purchaseOrder
                                                                        .value
                                                                        .items[idx]
                                                                        .qty -= inventory
                                                                        .filteredList[index]
                                                                        .unitConversion;
                                                                  } else {
                                                                    purchaseOrder
                                                                        .totalQuantity
                                                                        .value -= inventory
                                                                        .filteredList[index]
                                                                        .unitConversion;

                                                                    if (purchaseOrder
                                                                            .totalQuantity
                                                                            .value ==
                                                                        0) {
                                                                      purchaseOrder
                                                                          .purchaseOrder
                                                                          .value
                                                                          .items
                                                                          .remove(
                                                                            purchaseOrder.purchaseOrder.value.items[idx],
                                                                          );
                                                                    }
                                                                  }

                                                                  purchaseOrder
                                                                      .purchaseOrder
                                                                      .refresh();

                                                                  purchaseOrder
                                                                      .calculateSummary(
                                                                        wo: isWO,
                                                                      );
                                                                }
                                                              }
                                                            },
                                                            icon: Icon(
                                                              CupertinoIcons
                                                                  .minus_circle,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    // item total
                                                    Expanded(
                                                      child: Text(
                                                        idx >= 0
                                                            ? (purchaseOrder
                                                                          .purchaseOrder
                                                                          .value
                                                                          .items[idx]
                                                                          .qty
                                                                          .value *
                                                                      purchaseOrder
                                                                          .purchaseOrder
                                                                          .value
                                                                          .items[idx]
                                                                          .rate
                                                                          .value)
                                                                  .toStringAsFixed(
                                                                    2,
                                                                  )
                                                            : '0',
                                                        textAlign:
                                                            TextAlign.end,
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            } else {
                                              PurchaseOrderProduct product =
                                                  purchaseOrder
                                                      .purchaseOrder
                                                      .value
                                                      .items[index];
                                              return Row(
                                                children: [
                                                  // item name
                                                  Expanded(
                                                    flex: 2,
                                                    child: Text(
                                                      product.name.value,
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),

                                                  // rate
                                                  Expanded(
                                                    child: Text(
                                                      product.rate.value
                                                          .toStringAsFixed(2),
                                                      textAlign:
                                                          TextAlign.start,
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                  ),

                                                  // qty section
                                                     Expanded(
                                                      child: Text(
                                                        product.qty.value
                                                            .toString(),
                                                        textAlign: TextAlign
                                                            .center,
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                        ),
                                                      ),

                                                  ),

                                                  // bulk qty section

                                                     Expanded(
                                                      child: Text(
                                                        product.bulk.value
                                                            .toString(),
                                                        textAlign: TextAlign
                                                            .center,
                                                        style: TextStyle(
                                                          fontSize: 18,
                                                        ),
                                                      ),
                                                    ),


                                                  // item total
                                                  Expanded(
                                                    child: Text(
                                                      product.total.value
                                                          .toStringAsFixed(2),
                                                      textAlign: TextAlign.end,
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                              //   Obx(
                                              //   () => ListTile(
                                              //     title: Text(
                                              //       product.name.value,
                                              //     ),
                                              //     subtitle: Text(
                                              //       'Rs. ${product.rate.toStringAsFixed(2)}/-',
                                              //     ),
                                              //     trailing: Text(
                                              //       'x${product.qty}',
                                              //     ),
                                              //   ),
                                              // );
                                            }
                                          },
                                          separatorBuilder:
                                              (
                                                BuildContext context,
                                                int index,
                                              ) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 5.0,
                                                    ),
                                                child: Divider(thickness: 0.3),
                                              ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      // purchase order detail content
                      if (purchaseOrder.purchaseOrder.value.dealer.isNotEmpty)
                        Expanded(
                          child: Card(
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            margin: EdgeInsets.all(10),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                spacing: 10,
                                children: [
                                  // bill details
                                  if (!widget.isReturn && !widget.isLamachour)
                                    Column(
                                      spacing: 10,
                                      children: [
                                        // bill number
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: Colors.brown,
                                            ),
                                          ),
                                          child: Obx(
                                            () => TextFormField(
                                              keyboardType: TextInputType.text,
                                              controller:
                                                  purchaseOrder.bill.value,
                                              textInputAction:
                                                  TextInputAction.next,
                                              readOnly:
                                                  widget.purchaseOrder != null,
                                              decoration: InputDecoration(
                                                labelText: 'Bill No',
                                                hintText: 'SH-0356',
                                                hintStyle: TextStyle(
                                                  fontStyle: FontStyle.italic,
                                                ),
                                                contentPadding: EdgeInsets.all(
                                                  15,
                                                ),
                                                border: InputBorder.none,
                                              ),
                                            ),
                                          ),
                                        ),

                                        // cheque detail
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: Colors.brown,
                                            ),
                                          ),
                                          child: Obx(
                                            () => TextFormField(
                                              keyboardType:
                                                  TextInputType.number,
                                              controller:
                                                  purchaseOrder.cheque.value,
                                              textInputAction:
                                                  TextInputAction.next,
                                              readOnly: purchaseOrder
                                                  .purchaseOrder
                                                  .value
                                                  .chequed,
                                              decoration: InputDecoration(
                                                labelText: 'Cheque Number',
                                                hintText: '0189',
                                                hintStyle: TextStyle(
                                                  fontStyle: FontStyle.italic,
                                                ),
                                                contentPadding: EdgeInsets.all(
                                                  15,
                                                ),
                                                border: InputBorder.none,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                  Spacer(),

                                  Text(
                                    'ORDER SUMMARY',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),

                                  // gross total
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        keyboardType: TextInputType.number,
                                        controller:
                                            purchaseOrder.grossTotal.value,
                                        textInputAction: TextInputAction.next,
                                        readOnly: true,
                                        decoration: InputDecoration(
                                          hintText: '34567.45',
                                          labelText: 'Gross Total',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          contentPadding: EdgeInsets.all(15),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),

                                  if (!widget.isReturn)
                                    Column(
                                      spacing: 10,
                                      children: [
                                        Row(
                                          spacing: 5,
                                          children: [
                                            // discount percentage
                                            Expanded(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  border: Border.all(
                                                    color: Colors.brown,
                                                  ),
                                                ),
                                                child: Obx(
                                                  () => TextFormField(
                                                    keyboardType:
                                                        TextInputType.number,
                                                    controller: purchaseOrder
                                                        .totalDiscount
                                                        .value,
                                                    textInputAction:
                                                        TextInputAction.next,
                                                    readOnly:
                                                        widget.purchaseOrder !=
                                                        null,
                                                    onFieldSubmitted: (v) {
                                                      if (widget
                                                              .purchaseOrder ==
                                                          null) {
                                                        purchaseOrder
                                                                .totalDiscountAmount
                                                                .value
                                                                .text =
                                                            ((double.parse(v) /
                                                                        100) *
                                                                    double.parse(
                                                                      purchaseOrder
                                                                          .grossTotal
                                                                          .value
                                                                          .text,
                                                                    ))
                                                                .toStringAsFixed(
                                                                  2,
                                                                );
                                                        purchaseOrder
                                                            .calculateSummary(
                                                              wo: isWO,
                                                            );
                                                      }
                                                    },
                                                    decoration: InputDecoration(
                                                      labelText: 'Discount (%)',
                                                      hintText: '2.5',
                                                      hintStyle: TextStyle(
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                      contentPadding:
                                                          EdgeInsets.all(15),
                                                      border: InputBorder.none,
                                                    ),
                                                    // onFieldSubmitted: (v) =>
                                                    //     purchaseOrder.calculateSummary,
                                                  ),
                                                ),
                                              ),
                                            ),

                                            // total discount amount
                                            Expanded(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  border: Border.all(
                                                    color: Colors.brown,
                                                  ),
                                                ),
                                                child: Obx(
                                                  () => TextFormField(
                                                    keyboardType:
                                                        TextInputType.number,
                                                    controller: purchaseOrder
                                                        .totalDiscountAmount
                                                        .value,
                                                    textInputAction:
                                                        TextInputAction.next,
                                                    readOnly:
                                                        widget.purchaseOrder !=
                                                        null,
                                                    onFieldSubmitted: (v) {
                                                      if (widget
                                                              .purchaseOrder ==
                                                          null) {
                                                        purchaseOrder
                                                                .totalDiscount
                                                                .value
                                                                .text =
                                                            ((double.parse(v) /
                                                                        double.parse(
                                                                          purchaseOrder
                                                                              .grossTotal
                                                                              .value
                                                                              .text,
                                                                        )) *
                                                                    100)
                                                                .toStringAsFixed(
                                                                  2,
                                                                );
                                                        purchaseOrder
                                                            .calculateSummary(
                                                              wo: isWO,
                                                            );
                                                      }
                                                    },
                                                    decoration: InputDecoration(
                                                      labelText:
                                                          'Discount Amount',
                                                      hintText: '345',
                                                      hintStyle: TextStyle(
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                      contentPadding:
                                                          EdgeInsets.all(15),
                                                      border: InputBorder.none,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        // vat detail (read-only)
                                        if (!isWO)
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: Colors.brown,
                                              ),
                                            ),
                                            child: Obx(
                                              () => TextFormField(
                                                keyboardType:
                                                    TextInputType.number,
                                                controller: purchaseOrder
                                                    .vatAmount
                                                    .value,
                                                readOnly:
                                                    widget.purchaseOrder !=
                                                    null,
                                                textInputAction:
                                                    TextInputAction.next,
                                                onFieldSubmitted: (v) =>
                                                    purchaseOrder
                                                        .calculateSummary(
                                                          wo: isWO,
                                                        ),
                                                decoration: InputDecoration(
                                                  hintText: '125.5',
                                                  labelText: 'VAT (13%)',
                                                  hintStyle: TextStyle(
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                  contentPadding:
                                                      EdgeInsets.all(15),
                                                  border: InputBorder.none,
                                                ),
                                              ),
                                            ),
                                          ),

                                        // round off value
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: Colors.brown,
                                            ),
                                          ),
                                          child: Obx(
                                            () => TextFormField(
                                              keyboardType:
                                                  TextInputType.number,
                                              controller:
                                                  purchaseOrder.roundOff.value,
                                              readOnly:
                                                  widget.purchaseOrder != null,
                                              textInputAction:
                                                  TextInputAction.next,
                                              onFieldSubmitted: (v) =>
                                                  purchaseOrder
                                                      .calculateSummary(
                                                        wo: isWO,
                                                      ),
                                              decoration: InputDecoration(
                                                labelText: 'Round Off',
                                                hintText: '265.7',
                                                hintStyle: TextStyle(
                                                  fontStyle: FontStyle.italic,
                                                ),
                                                contentPadding: EdgeInsets.all(
                                                  15,
                                                ),
                                                border: InputBorder.none,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                  // net total
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        onTap: () {
                                          if (widget.purchaseOrder == null) {
                                            purchaseOrder.calculateSummary(
                                              wo: isWO,
                                            );
                                          }
                                        },
                                        keyboardType: TextInputType.number,
                                        controller:
                                            purchaseOrder.netTotal.value,
                                        textInputAction: TextInputAction.done,
                                        readOnly: true,
                                        decoration: InputDecoration(
                                          hintText: '46500.00',
                                          labelText: 'Net Total',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          contentPadding: EdgeInsets.all(15),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // action buttons
                                  (widget.purchaseOrder == null)
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10.0,
                                          ),
                                          child: Obx(
                                            () =>
                                                (purchaseOrder.processing.value)
                                                ? Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  )
                                                : Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    spacing: 10,
                                                    children: [
                                                      ElevatedButton.icon(
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.green,
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                vertical: 15,
                                                                horizontal: 30,
                                                              ),
                                                        ),
                                                        onPressed: () async {
                                                          if (purchaseOrder
                                                              .purchaseOrder
                                                              .value
                                                              .items
                                                              .isNotEmpty) {
                                                            await purchaseOrder
                                                                .postSummary(
                                                                  isPod:
                                                                      inventory
                                                                          .selectedDealer
                                                                          .value!
                                                                          .type ==
                                                                      'pods',
                                                                  isSnacks:
                                                                      inventory
                                                                          .selectedDealer
                                                                          .value!
                                                                          .type ==
                                                                      'snacks',
                                                                  isLamachour:
                                                                      widget
                                                                          .isLamachour,
                                                                  isReturn: widget
                                                                      .isReturn,
                                                                )
                                                                .then((e) {
                                                                  ScaffoldMessenger.of(
                                                                    context,
                                                                  ).showSnackBar(
                                                                    SnackBar(
                                                                      content: Text(
                                                                        (widget.isLamachour)
                                                                            ? 'Products added for Lamachour.'
                                                                            : (widget.isReturn)
                                                                            ? "Return bill created."
                                                                            : 'Order summary posted!',
                                                                      ),
                                                                    ),
                                                                  );
                                                                  Get.offAll(
                                                                    () =>
                                                                        Home(),
                                                                  );
                                                                })
                                                                .catchError((
                                                                  e,
                                                                ) {
                                                                  ScaffoldMessenger.of(
                                                                    context,
                                                                  ).showSnackBar(
                                                                    SnackBar(
                                                                      content:
                                                                          const Text(
                                                                            'Error posting summary!',
                                                                          ),
                                                                    ),
                                                                  );
                                                                });
                                                          }
                                                        },
                                                        icon: Icon(
                                                          CupertinoIcons
                                                              .floppy_disk,
                                                          color: Colors.white,
                                                          size: 24,
                                                        ),
                                                        label: Text(
                                                          'Save',
                                                          style:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 22,
                                                              ),
                                                        ),
                                                      ),

                                                      // ElevatedButton.icon(
                                                      //   style: ElevatedButton.styleFrom(
                                                      //     backgroundColor:
                                                      //         Colors.green,
                                                      //     padding:
                                                      //         EdgeInsets.symmetric(
                                                      //           vertical: 15,
                                                      //           horizontal: 30,
                                                      //         ),
                                                      //   ),
                                                      //   onPressed: () =>
                                                      //       purchaseOrder
                                                      //           .calculateSummary(
                                                      //             wo: isWO,
                                                      //           ),
                                                      //   icon: Icon(
                                                      //     Icons
                                                      //         .calculate_outlined,
                                                      //     color: Colors.white,
                                                      //     size: 24,
                                                      //   ),
                                                      //   label: Text(
                                                      //     'Summarize',
                                                      //     style: const TextStyle(
                                                      //       color: Colors.white,
                                                      //       fontSize: 22,
                                                      //     ),
                                                      //   ),
                                                      // ),
                                                    ],
                                                  ),
                                          ),
                                        )
                                      : SizedBox.shrink(),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
