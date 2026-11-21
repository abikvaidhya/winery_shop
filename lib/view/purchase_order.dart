import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/account.dart';
import 'package:winery_shop/controllers/inventory.dart';
import 'package:winery_shop/models/purchase_order.dart';
import 'package:winery_shop/view/components/loading_animations.dart';
import '../misc/custom_theme_data.dart';
import '../models/dealer.dart';
import '../models/purchase_order.dart' as model_purchase_order;
import '../controllers/purchase_order.dart' as controller_purchase_order;
import '../controllers/dealer.dart' as controller_dealer;
import '../view/home.dart';

class PurchaseOrder extends StatefulWidget {
   const PurchaseOrder({
    super.key,
    this.purchaseOrder,
    this.isLamachour = false,
    this.isReturn = false,
  });

  final bool
      isLamachour,
      isReturn;
  final model_purchase_order.PurchaseOrder? purchaseOrder;

  @override
  State<PurchaseOrder> createState() => _PurchaseOrderState();
}

class _PurchaseOrderState extends State<PurchaseOrder> {
  final _formKey = GlobalKey<FormState>();

  final controller_purchase_order.PurchaseOrder purchaseOrderController = Get.put(
    controller_purchase_order.PurchaseOrder(),
  );

  final Inventory inventoryController = Get.find<Inventory>();

  final Account accountController = Get.find<Account>();

  final controller_dealer.Dealer dealerController = Get.put(controller_dealer.Dealer());

  bool isWO = false;

  initialize() async {
    await dealerController.getDealers();
    inventoryController.selectedDealer = null.obs;
    await inventoryController.fetchProducts();

    inventoryController.searchController.value.clear();
  }

  // @override
  @override
  Widget build(BuildContext context) {


    if (widget.purchaseOrder == null || widget.isReturn) {
      initialize();
    }
    else {
      debugPrint('>> bill number: ${widget.purchaseOrder!.billNumber}');
      purchaseOrderController.purchaseOrder.value.billNumber =
      (widget.purchaseOrder!.billNumber);
      purchaseOrderController.bill.value.text =
          purchaseOrderController.purchaseOrder.value.billNumber;

      purchaseOrderController.purchaseOrder.value.dealer = (widget.purchaseOrder!.dealer);

      purchaseOrderController.purchaseOrder.value.cheque = (widget.purchaseOrder!.cheque);
      purchaseOrderController.cheque.value.text =
          purchaseOrderController.purchaseOrder.value.cheque;
      purchaseOrderController.purchaseOrder.value.chequed = widget.purchaseOrder!.chequed;
      purchaseOrderController.purchaseOrder.value.paid = widget.purchaseOrder!.paid;

      purchaseOrderController.purchaseOrder.value.items = (widget.purchaseOrder!.items);

      purchaseOrderController.purchaseOrder.value.netTotal =
      (widget.purchaseOrder!.netTotal);
      purchaseOrderController.netTotal.value.text = purchaseOrderController
          .purchaseOrder
          .value
          .netTotal
          .toStringAsFixed(2);

      purchaseOrderController.purchaseOrder.value.vat = (widget.purchaseOrder!.vat);
      purchaseOrderController.vatAmount.value.text = purchaseOrderController.purchaseOrder.value.vat
          .toStringAsFixed(2);

      purchaseOrderController.purchaseOrder.value.grossTotal =
      (widget.purchaseOrder!.grossTotal);
      purchaseOrderController.grossTotal.value.text = purchaseOrderController
          .purchaseOrder
          .value
          .grossTotal
          .toStringAsFixed(2);

      purchaseOrderController.purchaseOrder.value.discount =
      (widget.purchaseOrder!.discount);
      purchaseOrderController.totalDiscount.value.text = purchaseOrderController
          .purchaseOrder
          .value
          .discountAmount
          .toStringAsFixed(2);

      purchaseOrderController.purchaseOrder.value.discountAmount =
      (widget.purchaseOrder!.discountAmount);
      purchaseOrderController.totalDiscountAmount.value.text = purchaseOrderController
          .purchaseOrder
          .value
          .discountAmount
          .toStringAsFixed(2);
    }

    return (widget.purchaseOrder == null)
        ? poUI(context)
        : Scaffold(backgroundColor: Colors.brown.shade100, body: poUI(context));
  }

  Widget poUI(BuildContext context) {
    return Column(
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
                              // header
                              Row(
                                spacing: 10,
                                children: [
                                  if (accountController.isMobile.value ||
                                      widget.purchaseOrder != null)
                                    IconButton(
                                      onPressed: Get.back,
                                      icon: Icon(CupertinoIcons.back),
                                    ),
                                  Text(
                                    'PURCHASE ORDERS',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                      // color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),

                              // vendor
                              Row(
                                children: [
                                  if (accountController.isMobile.value)
                                    IconButton(
                                      onPressed: Get.back,
                                      icon: Icon(CupertinoIcons.back),
                                    ),
                                  if (accountController.isMobile.value)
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
                                      decoration: widget.purchaseOrder == null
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
                                                      focusColor:
                                                          Colors.transparent,
                                                      value:
                                                          purchaseOrderController
                                                              .purchaseOrder
                                                              .value
                                                              .dealer
                                                              .isEmpty
                                                          ? null
                                                          : purchaseOrderController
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
                                                        style: customThemeData(context)
                                                            .textTheme
                                                            .bodyMedium,
                                                      ),
                                                      icon: const Icon(
                                                        Icons
                                                            .keyboard_arrow_down,
                                                      ),
                                                      items: dealerController.filteredDealers.map((
                                                        Dealer dealer,
                                                      ) {
                                                        return DropdownMenuItem(
                                                          value: dealer.name,
                                                          child: Text(
                                                            dealer.name,
                                                            style:
                                                            customThemeData(context)
                                                                    .textTheme
                                                                    .bodyMedium,
                                                          ),
                                                        );
                                                      }).toList(),
                                                      onChanged: (String? newValue) async {
                                                        purchaseOrderController
                                                                .purchaseOrder
                                                                .value =
                                                            model_purchase_order.PurchaseOrder(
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

                                                        purchaseOrderController
                                                                .purchaseOrder
                                                                .value
                                                                .dealer =
                                                            newValue!;
                                                        debugPrint(
                                                          '>> selected vendor: ${purchaseOrderController.purchaseOrder.value.dealer}',
                                                        );

                                                        purchaseOrderController
                                                            .purchaseOrder
                                                            .refresh();

                                                        inventoryController
                                                            .selectedDealer = dealerController
                                                            .filteredDealers
                                                            .firstWhere(
                                                              (d) =>
                                                                  d.name
                                                                      .toLowerCase() ==
                                                                  purchaseOrderController
                                                                      .purchaseOrder
                                                                      .value
                                                                      .dealer
                                                                      .toLowerCase(),
                                                            )
                                                            .obs;

                                                        await inventoryController
                                                            .fetchProducts();

                                                        // set WO value for the selected dealer
                                                        isWO =
                                                            inventoryController
                                                                    .selectedDealer
                                                                    .value!
                                                                    .type ==
                                                                'pods' ||
                                                            inventoryController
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
                                                      purchaseOrderController
                                                          .purchaseOrder
                                                          .value
                                                          .dealer,
                                                      style: TextStyle(
                                                        fontSize: 22,
                                                      ),
                                                    ),
                                                    if (!purchaseOrderController
                                                        .purchaseOrder
                                                        .value
                                                        .paid)
                                                      (purchaseOrderController
                                                              .processing
                                                              .value)
                                                          ? ReportChipsShimmer()
                                                          : Row(
                                                              children: [
                                                                Checkbox(
                                                                  value: purchaseOrderController
                                                                      .purchaseOrder
                                                                      .value
                                                                      .chequed,
                                                                  onChanged: (bool? value) async {
                                                                    debugPrint(
                                                                      '>> changing purchase order chequed status to $value ',
                                                                    );
                                                                    await purchaseOrderController
                                                                        .updatePurchaseOrderStatus(
                                                                          status:
                                                                              value ??
                                                                              false,
                                                                        )
                                                                        .then((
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
                                                                        })
                                                                        .catchError((
                                                                          e,
                                                                        ) {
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
                                                    if (widget.purchaseOrder!
                                                        .paid)
                                                      Row(
                                                        spacing: 10,
                                                        children: [
                                                          Icon(
                                                            Icons.done_all,
                                                            color: Colors.green,
                                                          ),
                                                          Text(
                                                            'Paid',
                                                            style: TextStyle(
                                                              fontSize: 22,
                                                              color:
                                                                  Colors.green,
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
                              if (purchaseOrderController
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
                                            'PRODUCT NAME (${purchaseOrderController.purchaseOrder.value.items.length})',
                                            style: customThemeData(context).textTheme
                                                .labelSmall!
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'COST',
                                            style: customThemeData(context)
                                                .textTheme
                                                .labelSmall!
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.start,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'QTY (${purchaseOrderController.totalQuantity.value})',
                                            style: customThemeData(context)
                                                .textTheme
                                                .labelSmall!
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'BULK',
                                            style: customThemeData(context)
                                                .textTheme
                                                .labelSmall!
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            'TOTAL',
                                            style: customThemeData(context)
                                                .textTheme
                                                .labelSmall!
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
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
                              if (purchaseOrderController
                                  .purchaseOrder
                                  .value
                                  .dealer
                                  .isNotEmpty)
                                Expanded(
                                  child: Obx(
                                    () => ListView.separated(
                                      itemCount: widget.purchaseOrder == null
                                          ? inventoryController.filteredList.length
                                          : purchaseOrderController
                                                .purchaseOrder
                                                .value
                                                .items
                                                .length,
                                      shrinkWrap: true,
                                      physics: AlwaysScrollableScrollPhysics(),
                                      itemBuilder: (BuildContext context, int index) {
                                        if (widget.purchaseOrder == null) {
                                          int idx = purchaseOrderController
                                              .purchaseOrder
                                              .value
                                              .items
                                              .indexWhere(
                                                (e) =>
                                                    e.id.value ==
                                                    inventoryController
                                                        .filteredList[index]
                                                        .id,
                                              );

                                          return Obx(
                                            () => Row(
                                              children: [
                                                // item name
                                                Expanded(
                                                  flex: 2,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    spacing: 5,
                                                    children: [
                                                      Text(
                                                        inventoryController
                                                            .filteredList[index]
                                                            .name,
                                                        style: customThemeData(context)
                                                            .textTheme
                                                            .labelSmall!
                                                            .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                      ),
                                                      Text(
                                                        '(${inventoryController.filteredList[index].unitAmount} ${inventoryController.filteredList[index].unit})',
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                                // rate
                                                Expanded(
                                                  child: Text(
                                                    inventoryController
                                                        .filteredList[index]
                                                        .retailPrice
                                                        .toStringAsFixed(2),
                                                    textAlign: TextAlign.start,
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
                                                              id: inventoryController
                                                                  .filteredList[index]
                                                                  .id
                                                                  .obs,
                                                              name: inventoryController
                                                                  .filteredList[index]
                                                                  .name
                                                                  .obs,
                                                              qty: 1.obs,
                                                              stock: inventoryController
                                                                  .filteredList[index]
                                                                  .stock
                                                                  .obs,
                                                              rate: inventoryController
                                                                  .filteredList[index]
                                                                  .retailPrice
                                                                  .obs,
                                                              discount: 0.0.obs,
                                                              total: inventoryController
                                                                  .filteredList[index]
                                                                  .retailPrice
                                                                  .obs,
                                                              bulk: inventoryController
                                                                  .filteredList[index]
                                                                  .unitConversion
                                                                  .obs,
                                                            );

                                                            purchaseOrderController
                                                                .purchaseOrder
                                                                .value
                                                                .items
                                                                .add(product);
                                                          } else {
                                                            purchaseOrderController
                                                                .purchaseOrder
                                                                .value
                                                                .items[idx]
                                                                .qty++;
                                                            purchaseOrderController
                                                                .purchaseOrder
                                                                .value
                                                                .items[idx]
                                                                .total
                                                                .value += inventoryController
                                                                .filteredList[index]
                                                                .retailPrice;
                                                          }

                                                          purchaseOrderController
                                                              .purchaseOrder
                                                              .refresh();

                                                          purchaseOrderController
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
                                                              ? purchaseOrderController
                                                                    .purchaseOrder
                                                                    .value
                                                                    .items[idx]
                                                                    .qty
                                                                    .value
                                                                    .toString()
                                                              : '0',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                          ),
                                                        ),
                                                      ),

                                                      // decrease qty
                                                      IconButton(
                                                        onPressed: () {
                                                          if (idx > -1) {
                                                            if (purchaseOrderController
                                                                    .purchaseOrder
                                                                    .value
                                                                    .items[idx]
                                                                    .qty
                                                                    .value >
                                                                1) {
                                                              purchaseOrderController
                                                                  .purchaseOrder
                                                                  .value
                                                                  .items[idx]
                                                                  .qty--;
                                                              purchaseOrderController
                                                                  .purchaseOrder
                                                                  .value
                                                                  .items[idx]
                                                                  .total
                                                                  .value -= inventoryController
                                                                  .filteredList[index]
                                                                  .retailPrice;
                                                            } else {
                                                              purchaseOrderController
                                                                  .totalQuantity
                                                                  .value--;

                                                              purchaseOrderController
                                                                  .purchaseOrder
                                                                  .value
                                                                  .items
                                                                  .remove(
                                                                    purchaseOrderController
                                                                        .purchaseOrder
                                                                        .value
                                                                        .items[idx],
                                                                  );
                                                            }

                                                            purchaseOrderController
                                                                .purchaseOrder
                                                                .refresh();

                                                            purchaseOrderController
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
                                                            inventoryController
                                                                .filteredList[index]
                                                                .unitConversion
                                                                .toString(),
                                                          );
                                                          if (inventoryController
                                                                  .filteredList[index]
                                                                  .unitConversion >
                                                              1) {
                                                            if (idx == -1) {
                                                              PurchaseOrderProduct
                                                              product = PurchaseOrderProduct(
                                                                id: inventoryController
                                                                    .filteredList[index]
                                                                    .id
                                                                    .obs,
                                                                name: inventoryController
                                                                    .filteredList[index]
                                                                    .name
                                                                    .obs,
                                                                qty: inventoryController
                                                                    .filteredList[index]
                                                                    .unitConversion
                                                                    .toInt()
                                                                    .obs,
                                                                stock: inventoryController
                                                                    .filteredList[index]
                                                                    .stock
                                                                    .obs,
                                                                rate: inventoryController
                                                                    .filteredList[index]
                                                                    .retailPrice
                                                                    .obs,
                                                                discount:
                                                                    0.0.obs,
                                                                total:
                                                                    (inventoryController.filteredList[index].retailPrice *
                                                                            inventoryController.filteredList[index].qty)
                                                                        .obs,
                                                                bulk: inventoryController
                                                                    .filteredList[index]
                                                                    .unitConversion
                                                                    .obs,
                                                              );

                                                              purchaseOrderController
                                                                  .purchaseOrder
                                                                  .value
                                                                  .items
                                                                  .add(product);
                                                            } else {
                                                              purchaseOrderController
                                                                  .purchaseOrder
                                                                  .value
                                                                  .items[idx]
                                                                  .qty += inventoryController
                                                                  .filteredList[index]
                                                                  .unitConversion;
                                                            }
                                                            purchaseOrderController
                                                                .purchaseOrder
                                                                .refresh();

                                                            purchaseOrderController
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
                                                          inventoryController
                                                              .filteredList[index]
                                                              .unitConversion
                                                              .toString(),
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                          ),
                                                        ),
                                                      ),

                                                      // decrease qty
                                                      IconButton(
                                                        onPressed: () {
                                                          if (inventoryController
                                                                  .filteredList[index]
                                                                  .unitConversion >
                                                              1) {
                                                            if (idx > -1) {
                                                              if (purchaseOrderController
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items[idx]
                                                                      .qty
                                                                      .value >=
                                                                  inventoryController
                                                                      .filteredList[index]
                                                                      .unitConversion) {
                                                                purchaseOrderController
                                                                    .purchaseOrder
                                                                    .value
                                                                    .items[idx]
                                                                    .qty -= inventoryController
                                                                    .filteredList[index]
                                                                    .unitConversion;
                                                              } else {
                                                                purchaseOrderController
                                                                    .totalQuantity
                                                                    .value -= inventoryController
                                                                    .filteredList[index]
                                                                    .unitConversion;

                                                                if (purchaseOrderController
                                                                        .totalQuantity
                                                                        .value ==
                                                                    0) {
                                                                  purchaseOrderController
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items
                                                                      .remove(
                                                                        purchaseOrderController
                                                                            .purchaseOrder
                                                                            .value
                                                                            .items[idx],
                                                                      );
                                                                }
                                                              }

                                                              purchaseOrderController
                                                                  .purchaseOrder
                                                                  .refresh();

                                                              purchaseOrderController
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
                                                        ? (purchaseOrderController
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items[idx]
                                                                      .qty
                                                                      .value *
                                                                  purchaseOrderController
                                                                      .purchaseOrder
                                                                      .value
                                                                      .items[idx]
                                                                      .rate
                                                                      .value)
                                                              .toStringAsFixed(
                                                                2,
                                                              )
                                                        : '0',
                                                    textAlign: TextAlign.end,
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
                                              purchaseOrderController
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
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),

                                              // rate
                                              Expanded(
                                                child: Text(
                                                  product.rate.value
                                                      .toStringAsFixed(2),
                                                  textAlign: TextAlign.start,
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                  ),
                                                ),
                                              ),

                                              // qty section
                                              Expanded(
                                                child: Text(
                                                  product.qty.value.toString(),
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                  ),
                                                ),
                                              ),

                                              // bulk qty section
                                              Expanded(
                                                child: Text(
                                                  product.bulk.value.toString(),
                                                  textAlign: TextAlign.center,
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
                                          (BuildContext context, int index) =>
                                              Padding(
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
                  if (purchaseOrderController.purchaseOrder.value.dealer.isNotEmpty)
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
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.brown),
                                      ),
                                      child: Obx(
                                        () => TextFormField(
                                          keyboardType: TextInputType.text,
                                          controller: purchaseOrderController.bill.value,
                                          textInputAction: TextInputAction.next,
                                          readOnly:
                                              widget.purchaseOrder != null,
                                          decoration: InputDecoration(
                                            labelText: 'Bill No',
                                            hintText: 'SH-0356',
                                            hintStyle: TextStyle(
                                              fontStyle: FontStyle.italic,
                                            ),
                                            contentPadding: EdgeInsets.all(15),
                                            border: InputBorder.none,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // cheque detail
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.brown),
                                      ),
                                      child: Obx(
                                        () => TextFormField(
                                          keyboardType: TextInputType.number,
                                          controller:
                                              purchaseOrderController.cheque.value,
                                          textInputAction: TextInputAction.next,
                                          readOnly: purchaseOrderController
                                              .purchaseOrder
                                              .value
                                              .chequed,
                                          decoration: InputDecoration(
                                            labelText: 'Cheque Number',
                                            hintText: '0189',
                                            hintStyle: TextStyle(
                                              fontStyle: FontStyle.italic,
                                            ),
                                            contentPadding: EdgeInsets.all(15),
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
                                    controller: purchaseOrderController.grossTotal.value,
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
                                                controller: purchaseOrderController
                                                    .totalDiscount
                                                    .value,
                                                textInputAction:
                                                    TextInputAction.next,
                                                readOnly:
                                                    widget.purchaseOrder !=
                                                    null,
                                                onFieldSubmitted: (v) {
                                                  if (widget.purchaseOrder ==
                                                      null) {
                                                    purchaseOrderController
                                                            .totalDiscountAmount
                                                            .value
                                                            .text =
                                                        ((double.parse(v) /
                                                                    100) *
                                                                double.parse(
                                                                  purchaseOrderController
                                                                      .grossTotal
                                                                      .value
                                                                      .text,
                                                                ))
                                                            .toStringAsFixed(2);
                                                    purchaseOrderController
                                                        .calculateSummary(
                                                          wo: isWO,
                                                        );
                                                  }
                                                },
                                                decoration: InputDecoration(
                                                  labelText: 'Discount (%)',
                                                  hintText: '2.5',
                                                  hintStyle: TextStyle(
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                  contentPadding:
                                                      EdgeInsets.all(15),
                                                  border: InputBorder.none,
                                                ),
                                                // onFieldSubmitted: (v) =>
                                                //     purchaseOrderController.calculateSummary,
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
                                                controller: purchaseOrderController
                                                    .totalDiscountAmount
                                                    .value,
                                                textInputAction:
                                                    TextInputAction.next,
                                                readOnly:
                                                    widget.purchaseOrder !=
                                                    null,
                                                onFieldSubmitted: (v) {
                                                  if (widget.purchaseOrder ==
                                                      null) {
                                                    purchaseOrderController
                                                            .totalDiscount
                                                            .value
                                                            .text =
                                                        ((double.parse(v) /
                                                                    double.parse(
                                                                      purchaseOrderController
                                                                          .grossTotal
                                                                          .value
                                                                          .text,
                                                                    )) *
                                                                100)
                                                            .toStringAsFixed(2);
                                                    purchaseOrderController
                                                        .calculateSummary(
                                                          wo: isWO,
                                                        );
                                                  }
                                                },
                                                decoration: InputDecoration(
                                                  labelText: 'Discount Amount',
                                                  hintText: '345',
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
                                        ),
                                      ],
                                    ),

                                    // vat detail (read-only)
                                    if (!isWO)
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
                                            keyboardType: TextInputType.number,
                                            controller:
                                                purchaseOrderController.vatAmount.value,
                                            readOnly:
                                                widget.purchaseOrder != null,
                                            textInputAction:
                                                TextInputAction.next,
                                            onFieldSubmitted: (v) =>
                                                purchaseOrderController.calculateSummary(
                                                  wo: isWO,
                                                ),
                                            decoration: InputDecoration(
                                              hintText: '125.5',
                                              labelText: 'VAT (13%)',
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

                                    // round off value
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.brown),
                                      ),
                                      child: Obx(
                                        () => TextFormField(
                                          keyboardType: TextInputType.number,
                                          controller:
                                              purchaseOrderController.roundOff.value,
                                          readOnly:
                                              widget.purchaseOrder != null,
                                          textInputAction: TextInputAction.next,
                                          onFieldSubmitted: (v) => purchaseOrderController
                                              .calculateSummary(wo: isWO),
                                          decoration: InputDecoration(
                                            labelText: 'Round Off',
                                            hintText: '265.7',
                                            hintStyle: TextStyle(
                                              fontStyle: FontStyle.italic,
                                            ),
                                            contentPadding: EdgeInsets.all(15),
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
                                        purchaseOrderController.calculateSummary(
                                          wo: isWO,
                                        );
                                      }
                                    },
                                    keyboardType: TextInputType.number,
                                    controller: purchaseOrderController.netTotal.value,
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
                                        () => (purchaseOrderController.processing.value)
                                            ? Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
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
                                                      if (purchaseOrderController
                                                          .purchaseOrder
                                                          .value
                                                          .items
                                                          .isNotEmpty) {
                                                        await purchaseOrderController
                                                            .postSummary(
                                                              isPod:
                                                                  inventoryController
                                                                      .selectedDealer
                                                                      .value!
                                                                      .type ==
                                                                  'pods',
                                                              isSnacks:
                                                                  inventoryController
                                                                      .selectedDealer
                                                                      .value!
                                                                      .type ==
                                                                  'snacks',
                                                              isLamachour: widget.isLamachour,
                                                              isReturn: widget.isReturn,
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
                                                                () => Home(),
                                                              );
                                                            })
                                                            .catchError((e) {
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
                                                      style: const TextStyle(
                                                        color: Colors.white,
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
                                                  //       purchaseOrderController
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
    );
  }
}
