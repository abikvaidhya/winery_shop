import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/inventory.dart';
import 'package:winery_shop/models/purchase_order.dart';
import '../models/dealer.dart';
import '../models/purchase_order.dart' as model_purchase_order;
import '../controllers/purchase_order.dart' as controller_purchase_order;
import '../controllers/dealer.dart' as controller_dealer;
import '../screens/home.dart';
// import '../models/product.dart' as model_product;

class PurchaseOrder extends StatefulWidget {
  const PurchaseOrder({
    super.key,
    this.purchaseOrder,
    this.isPods = false,
    this.isSnacks = false,
    this.isLamachour = false,
    this.isReturn = false,
  });

  final bool isPods, isSnacks, isLamachour, isReturn;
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
  controller_dealer.Dealer dealer = Get.put(controller_dealer.Dealer());

  @override
  void initState() {
    super.initState();
    if (widget.purchaseOrder == null || widget.isReturn) {
      initialize();
    } else {
      debugPrint(
        '>> bill number: ${purchaseOrder.purchaseOrder.value.billNumber}',
      );
      purchaseOrder.purchaseOrder.value.billNumber =
          (widget.purchaseOrder!.billNumber);
      purchaseOrder.bill.value.text =
          purchaseOrder.purchaseOrder.value.billNumber;

      purchaseOrder.purchaseOrder.value.dealer = (widget.purchaseOrder!.dealer);

      purchaseOrder.purchaseOrder.value.cheque = (widget.purchaseOrder!.cheque);
      purchaseOrder.cheque.value.text =
          purchaseOrder.purchaseOrder.value.cheque;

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
    await dealer.getDealers(isPods: widget.isPods);
    await inventory.fetchProducts();

    inventory.searchController.value.clear();
  }

  @override
  void dispose() {
    super.dispose();
    Get.delete<controller_purchase_order.PurchaseOrder>();
    Get.delete<controller_dealer.Dealer>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isReturn
              ? 'Debit Note'
              : 'Purchase Order${widget.isPods
                    ? " (PODs)"
                    : widget.isSnacks
                    ? " (Snacks)"
                    : ""}',
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: (widget.purchaseOrder == null)
          ? Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Obx(
                () => (purchaseOrder.processing.value)
                    ? Center(child: CircularProgressIndicator())
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 30,
                        children: [
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(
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
                                      isPod: widget.isPods,
                                      isSnacks: widget.isSnacks,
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
                                      Get.offAll(() => Home());
                                    })
                                    .catchError((e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                            'Error posting summary!',
                                          ),
                                        ),
                                      );
                                    });
                              }
                            },
                            icon: Icon(
                              Icons.save,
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

                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(
                                vertical: 15,
                                horizontal: 30,
                              ),
                            ),
                            onPressed: () => purchaseOrder.calculateSummary(
                              wo: widget.isPods || widget.isSnacks,
                            ),
                            icon: Icon(
                              Icons.calculate_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            label: Text(
                              'Summarize',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            )
          : SizedBox.shrink(),

      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Column(
              children: [
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: Obx(
                      () => Column(
                        spacing: 20,
                        children: [
                          // header
                          if (!widget.isLamachour)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 10,
                              children: [
                                // vendor
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: Obx(
                                        () => DropdownButton(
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
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 15,
                                          ),
                                          isExpanded: false,
                                          hint: Text(
                                            'Select vendor',
                                            style: TextStyle(
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_down,
                                          ),
                                          items: dealer.filteredDealers.map((
                                            Dealer dealer,
                                          ) {
                                            return DropdownMenuItem(
                                              value: dealer.name,
                                              child: Text(dealer.name),
                                            );
                                          }).toList(),
                                          onChanged: (String? newValue) async {
                                            purchaseOrder.purchaseOrder.value =
                                                model_purchase_order.PurchaseOrder(
                                                  netTotal: 0.0,
                                                  grossTotal: 0.0,
                                                  discount: 0.0,
                                                  discountAmount: 0.0,
                                                  vat: 0.0,
                                                  roundOff: 0.0,
                                                  billNumber: '',
                                                  dealer: '',
                                                  items:
                                                      <
                                                        model_purchase_order.PurchaseOrderProduct
                                                      >[],
                                                  cheque: '',
                                                  createdAt: DateTime.now(),
                                                  paid: false,
                                                  paymentDate: DateTime.now(),
                                                );

                                            purchaseOrder
                                                    .purchaseOrder
                                                    .value
                                                    .dealer =
                                                newValue!;
                                            debugPrint(
                                              '>> selected vendor: ${purchaseOrder.purchaseOrder.value.dealer}',
                                            );

                                            purchaseOrder.purchaseOrder
                                                .refresh();

                                            inventory.selectedDealer = dealer
                                                .filteredDealers
                                                .firstWhere(
                                                  (d) =>
                                                      d.name.toLowerCase() ==
                                                      purchaseOrder
                                                          .purchaseOrder
                                                          .value
                                                          .dealer
                                                          .toLowerCase(),
                                                )
                                                .obs;

                                            await inventory.fetchProducts();
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                if (!widget.isReturn && !widget.isLamachour)
                                  Expanded(
                                    child: Column(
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
                                              readOnly:
                                                  widget.purchaseOrder != null,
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
                                  ),
                              ],
                            ),

                          // purchase order content
                          if (purchaseOrder
                              .purchaseOrder
                              .value
                              .dealer
                              .isNotEmpty)
                            Expanded(
                              child: Row(
                                spacing: 10,
                                children: [
                                  // purchased items
                                  Expanded(
                                    flex: 2,
                                    child: Column(
                                      spacing: 10,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Obx(
                                          () => Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Product list (${purchaseOrder.totalItems.value}/${purchaseOrder.totalQuantity.value})',
                                                style: TextStyle(fontSize: 20),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // purchase order items
                                        Expanded(
                                          child: Obx(
                                            () => ListView.builder(
                                              itemCount:
                                                  inventory.filteredList.length,
                                              shrinkWrap: true,
                                              physics:
                                                  AlwaysScrollableScrollPhysics(),
                                              itemBuilder: (BuildContext context, int index) {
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
                                                  () => ListTile(
                                                    // add
                                                    leading: IconButton(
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
                                                            discount: 0.0.obs,
                                                            total:
                                                                (inventory
                                                                            .filteredList[index]
                                                                            .retailPrice *
                                                                        inventory
                                                                            .filteredList[index]
                                                                            .qty)
                                                                    .obs,
                                                          );

                                                          purchaseOrder
                                                              .purchaseOrder
                                                              .value
                                                              .items
                                                              .add(product);
                                                        } else {
                                                          purchaseOrder
                                                              .purchaseOrder
                                                              .value
                                                              .items[idx]
                                                              .qty++;
                                                        }

                                                        purchaseOrder
                                                            .purchaseOrder
                                                            .refresh();

                                                        purchaseOrder
                                                            .calculateSummary(
                                                              wo:
                                                                  widget
                                                                      .isPods ||
                                                                  widget
                                                                      .isSnacks,
                                                            );
                                                      },
                                                      icon: Icon(
                                                        Icons
                                                            .add_circle_outline_outlined,
                                                      ),
                                                    ),

                                                    title: Text(
                                                      inventory
                                                          .filteredList[index]
                                                          .name,
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                    ),
                                                    subtitle: (idx == -1)
                                                        ? null
                                                        : Text(
                                                            '${purchaseOrder.purchaseOrder.value.items[idx].rate.value.toStringAsFixed(2)} x ${purchaseOrder.purchaseOrder.value.items[idx].qty.value.toString()} = ${(purchaseOrder.purchaseOrder.value.items[idx].rate.value * purchaseOrder.purchaseOrder.value.items[idx].qty.value).toStringAsFixed(2)}',
                                                          ),

                                                    // remove/delete
                                                    trailing: IconButton(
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
                                                                wo:
                                                                    widget
                                                                        .isPods ||
                                                                    widget
                                                                        .isSnacks,
                                                              );
                                                        }
                                                      },
                                                      icon: Icon(
                                                        Icons
                                                            .remove_circle_outline,
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // purchase order summary
                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        spacing: 10,
                                        children: [
                                          // gross total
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
                                                    .grossTotal
                                                    .value,
                                                textInputAction:
                                                    TextInputAction.next,
                                                readOnly: true,
                                                decoration: InputDecoration(
                                                  hintText: '34567.45',
                                                  labelText: 'Gross Total',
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

                                          if (!widget.isReturn)
                                            Column(
                                              spacing: 10,
                                              children: [
                                                // discount percentage
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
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
                                                      controller: purchaseOrder
                                                          .totalDiscount
                                                          .value,
                                                      textInputAction:
                                                          TextInputAction.next,
                                                      readOnly:
                                                          widget
                                                              .purchaseOrder !=
                                                          null,
                                                      onFieldSubmitted: (v) {
                                                        if (widget
                                                                .purchaseOrder ==
                                                            null) {
                                                          purchaseOrder
                                                                  .totalDiscountAmount
                                                                  .value
                                                                  .text =
                                                              ((double.parse(
                                                                            v,
                                                                          ) /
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
                                                                wo:
                                                                    widget
                                                                        .isPods ||
                                                                    widget
                                                                        .isSnacks,
                                                              );
                                                        }
                                                      },
                                                      decoration:
                                                          InputDecoration(
                                                            labelText:
                                                                'Discount (%)',
                                                            hintText: '2.5',
                                                            hintStyle: TextStyle(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                            ),
                                                            contentPadding:
                                                                EdgeInsets.all(
                                                                  15,
                                                                ),
                                                            border: InputBorder
                                                                .none,
                                                          ),
                                                      // onFieldSubmitted: (v) =>
                                                      //     purchaseOrder.calculateSummary,
                                                    ),
                                                  ),
                                                ),

                                                // total discount amount
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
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
                                                      controller: purchaseOrder
                                                          .totalDiscountAmount
                                                          .value,
                                                      textInputAction:
                                                          TextInputAction.next,
                                                      onFieldSubmitted: (v) {
                                                        if (widget
                                                                .purchaseOrder ==
                                                            null) {
                                                          purchaseOrder
                                                                  .totalDiscount
                                                                  .value
                                                                  .text =
                                                              ((double.parse(
                                                                            v,
                                                                          ) /
                                                                          double.parse(
                                                                            purchaseOrder.grossTotal.value.text,
                                                                          )) *
                                                                      100)
                                                                  .toStringAsFixed(
                                                                    2,
                                                                  );
                                                          purchaseOrder
                                                              .calculateSummary(
                                                                wo:
                                                                    widget
                                                                        .isPods ||
                                                                    widget
                                                                        .isSnacks,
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
                                                        border:
                                                            InputBorder.none,
                                                      ),
                                                    ),
                                                  ),
                                                ),

                                                // vat detail (read-only)
                                                if (!widget.isPods &&
                                                    !widget.isSnacks)
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                      border: Border.all(
                                                        color: Colors.brown,
                                                      ),
                                                    ),
                                                    child: Obx(
                                                      () => TextFormField(
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                        controller:
                                                            purchaseOrder
                                                                .vatAmount
                                                                .value,
                                                        readOnly:
                                                            widget
                                                                .purchaseOrder !=
                                                            null,
                                                        textInputAction:
                                                            TextInputAction
                                                                .next,
                                                        onFieldSubmitted: (v) =>
                                                            purchaseOrder
                                                                .calculateSummary(
                                                                  wo:
                                                                      widget
                                                                          .isPods ||
                                                                      widget
                                                                          .isSnacks,
                                                                ),
                                                        decoration: InputDecoration(
                                                          hintText: '125.5',
                                                          labelText:
                                                              'VAT (13%)',
                                                          hintStyle: TextStyle(
                                                            fontStyle: FontStyle
                                                                .italic,
                                                          ),
                                                          contentPadding:
                                                              EdgeInsets.all(
                                                                15,
                                                              ),
                                                          border:
                                                              InputBorder.none,
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                // round off value
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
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
                                                      controller: purchaseOrder
                                                          .roundOff
                                                          .value,
                                                      readOnly:
                                                          widget
                                                              .purchaseOrder !=
                                                          null,
                                                      textInputAction:
                                                          TextInputAction.next,
                                                      onFieldSubmitted: (v) =>
                                                          purchaseOrder
                                                              .calculateSummary(
                                                                wo:
                                                                    widget
                                                                        .isPods ||
                                                                    widget
                                                                        .isSnacks,
                                                              ),
                                                      decoration:
                                                          InputDecoration(
                                                            labelText:
                                                                'Round Off',
                                                            hintText: '265.7',
                                                            hintStyle: TextStyle(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                            ),
                                                            contentPadding:
                                                                EdgeInsets.all(
                                                                  15,
                                                                ),
                                                            border: InputBorder
                                                                .none,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                          // net total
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
                                                onTap: () {
                                                  if (widget.purchaseOrder ==
                                                      null) {
                                                    purchaseOrder
                                                        .calculateSummary(
                                                          wo:
                                                              widget.isPods ||
                                                              widget.isSnacks,
                                                        );
                                                  }
                                                },
                                                keyboardType:
                                                    TextInputType.number,
                                                controller: purchaseOrder
                                                    .netTotal
                                                    .value,
                                                textInputAction:
                                                    TextInputAction.done,
                                                readOnly: true,
                                                decoration: InputDecoration(
                                                  hintText: '46500.00',
                                                  labelText: 'Net Total',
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
                                        ],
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
                ),
                // SizedBox(height: 40),
              ],
            ),
          ),
          if (widget.purchaseOrder != null)
            Container(
              height: MediaQuery.sizeOf(context).height,
              width: MediaQuery.sizeOf(context).width,
              color: Colors.transparent,
            ),
        ],
      ),
    );
  }

  // product selection bottom sheet
  // _displayBottomSheet() {
  //   final formKey = GlobalKey<FormState>();
  //   FocusNode focusNode = FocusNode();
  //   Rx<TextEditingController> name = TextEditingController().obs,
  //       qty = TextEditingController().obs,
  //       rate = TextEditingController().obs,
  //       disc = TextEditingController(text: '0.0').obs,
  //       total = TextEditingController().obs;
  //   controller_purchase_order.PurchaseOrder purchaseOrder = Get.put(
  //     controller_purchase_order.PurchaseOrder(),
  //   );
  //   Rx<model_product.Product>? tempProduct;
  //
  //   Get.bottomSheet(
  //     StatefulBuilder(
  //       builder: (BuildContext context, void Function(void Function()) setState) {
  //         return Form(
  //           key: formKey,
  //           child: Container(
  //             margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  //             // height: 1000,
  //             width: 600,
  //             child: SingleChildScrollView(
  //               child: Column(
  //                 spacing: 20,
  //                 children: [
  //                   Text('Product detail', style: TextStyle(fontSize: 20)),
  //                   // item name
  //                   Container(
  //                     decoration: BoxDecoration(
  //                       borderRadius: BorderRadius.circular(20),
  //                       border: Border.all(color: Colors.brown),
  //                     ),
  //                     padding: EdgeInsets.symmetric(
  //                       horizontal: 15,
  //                       vertical: 5,
  //                     ),
  //                     child: Autocomplete<model_product.Product>(
  //                       optionsBuilder: (TextEditingValue textEditingValue) {
  //                         if (textEditingValue.text == '') {
  //                           return const Iterable<
  //                             model_product.Product
  //                           >.empty();
  //                         }
  //                         return inventory.filteredList.where((
  //                           model_product.Product product,
  //                         ) {
  //                           return (product.name.toLowerCase().contains(
  //                             textEditingValue.text.toLowerCase(),
  //                           ));
  //                         });
  //                       },
  //                       displayStringForOption:
  //                           (model_product.Product product) => product.name,
  //                       onSelected: (model_product.Product selection) {
  //                         setState(() {
  //                           tempProduct = selection.obs;
  //                         });
  //                         name.value.text = selection.name;
  //                         qty.value.text = '0';
  //                         rate.value.text = selection.retailPrice
  //                             .toStringAsFixed(2);
  //                         debugPrint(
  //                           'You just selected ${selection.name} | stock count: ${selection.stock}',
  //                         );
  //                       },
  //                       focusNode: focusNode,
  //                       textEditingController: name.value,
  //                     ),
  //                   ),
  //
  //                   // item quantity
  //                   Row(
  //                     children: [
  //                       Expanded(
  //                         child: Container(
  //                           decoration: BoxDecoration(
  //                             borderRadius: BorderRadius.circular(20),
  //                             border: Border.all(color: Colors.brown),
  //                           ),
  //                           child: TextFormField(
  //                             keyboardType: TextInputType.number,
  //                             controller: qty.value,
  //                             textInputAction: TextInputAction.next,
  //                             decoration: InputDecoration(
  //                               hintText: '24',
  //                               labelText: 'Quantity',
  //                               hintStyle: TextStyle(
  //                                 fontStyle: FontStyle.italic,
  //                               ),
  //                               contentPadding: EdgeInsets.all(15),
  //                               border: InputBorder.none,
  //                             ),
  //                             validator: (value) {
  //                               if (value == null || value.isEmpty) {
  //                                 return 'Please enter quantity!';
  //                               }
  //                               return null;
  //                             },
  //                             onTapOutside: (v) {
  //                               if (rate.value.text.isNotEmpty &&
  //                                   qty.value.text.isNotEmpty) {
  //                                 double tempTotal =
  //                                     (double.parse(rate.value.text) *
  //                                     double.parse(qty.value.text));
  //
  //                                 total.value.text =
  //                                     (tempTotal -
  //                                             double.parse(disc.value.text))
  //                                         .toStringAsFixed(2);
  //                               }
  //                             },
  //                             onFieldSubmitted: (v) {
  //                               if (rate.value.text.isNotEmpty &&
  //                                   v.isNotEmpty) {
  //                                 double tempTotal =
  //                                     (double.parse(rate.value.text) *
  //                                     double.parse(v));
  //
  //                                 total.value.text =
  //                                     (tempTotal -
  //                                             double.parse(disc.value.text))
  //                                         .toStringAsFixed(2);
  //                               }
  //                             },
  //                           ),
  //                         ),
  //                       ),
  //                       // if (tempProduct != null)
  //                       Text(
  //                         ' + ${tempProduct != null ? tempProduct!.value.stock : 0}',
  //                       ),
  //                     ],
  //                   ),
  //
  //                   // retail price without VAT
  //                   if (!widget.isReturn && !widget.isLamachour)
  //                     Container(
  //                       decoration: BoxDecoration(
  //                         borderRadius: BorderRadius.circular(20),
  //                         border: Border.all(color: Colors.brown),
  //                       ),
  //                       child: TextFormField(
  //                         keyboardType: TextInputType.number,
  //                         controller: rate.value,
  //                         enabled: !widget.isLamachour,
  //                         textInputAction: TextInputAction.next,
  //                         decoration: InputDecoration(
  //                           hintText: '349.93',
  //                           labelText: 'Rate',
  //                           hintStyle: TextStyle(fontStyle: FontStyle.italic),
  //                           contentPadding: EdgeInsets.all(15),
  //                           border: InputBorder.none,
  //                         ),
  //                         validator: (value) {
  //                           if (value == null || value.isEmpty) {
  //                             return 'Please enter rate for the item!';
  //                           }
  //                           return null;
  //                         },
  //                       ),
  //                     ),
  //
  //                   // max discount
  //                   if (!widget.isReturn && !widget.isLamachour)
  //                     Container(
  //                       decoration: BoxDecoration(
  //                         borderRadius: BorderRadius.circular(20),
  //                         border: Border.all(color: Colors.brown),
  //                       ),
  //                       child: TextFormField(
  //                         keyboardType: TextInputType.number,
  //                         enabled: !widget.isLamachour,
  //                         controller: disc.value,
  //                         textInputAction: TextInputAction.next,
  //                         decoration: InputDecoration(
  //                           hintText: '2.3',
  //                           labelText: 'Discount',
  //                           hintStyle: TextStyle(fontStyle: FontStyle.italic),
  //                           contentPadding: EdgeInsets.all(15),
  //                           border: InputBorder.none,
  //                         ),
  //                       ),
  //                     ),
  //
  //                   // total amount without VAT (auto calculated)
  //                   Container(
  //                     decoration: BoxDecoration(
  //                       borderRadius: BorderRadius.circular(20),
  //                       border: Border.all(color: Colors.brown),
  //                     ),
  //                     child: Obx(
  //                       () => TextFormField(
  //                         onTap: () {
  //                           if (rate.value.text.isNotEmpty &&
  //                               qty.value.text.isNotEmpty) {
  //                             double tempTotal =
  //                                 (double.parse(rate.value.text) *
  //                                 double.parse(qty.value.text));
  //
  //                             total.value.text =
  //                                 (tempTotal - double.parse(disc.value.text))
  //                                     .toStringAsFixed(2);
  //                           }
  //                         },
  //                         readOnly: true,
  //                         keyboardType: TextInputType.number,
  //                         controller: total.value,
  //                         textInputAction: TextInputAction.done,
  //                         decoration: InputDecoration(
  //                           hintText: '20995.8',
  //                           labelText: 'Total',
  //                           hintStyle: TextStyle(fontStyle: FontStyle.italic),
  //                           contentPadding: EdgeInsets.all(15),
  //                           border: InputBorder.none,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //
  //                   // buttons
  //                   Row(
  //                     spacing: 10,
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       // cancel
  //                       ElevatedButton(
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: Colors.red,
  //                           padding: EdgeInsets.symmetric(
  //                             vertical: 15,
  //                             horizontal: 30,
  //                           ),
  //                         ),
  //                         onPressed: () {
  //                           name.value.clear();
  //                           qty.value.clear();
  //                           rate.value.clear();
  //                           disc.value.clear();
  //                           total.value.clear();
  //                           Get.back();
  //                         },
  //                         child: Text(
  //                           'Cancel',
  //                           style: const TextStyle(
  //                             color: Colors.white,
  //                             fontSize: 22,
  //                           ),
  //                         ),
  //                       ),
  //
  //                       // save added item
  //                       ElevatedButton(
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: Colors.green,
  //                           padding: EdgeInsets.symmetric(
  //                             vertical: 15,
  //                             horizontal: 30,
  //                           ),
  //                         ),
  //                         onPressed: () {
  //                           if (formKey.currentState!.validate() &&
  //                               tempProduct != null) {
  //                             tempProduct!.value.retailPrice =
  //                                 double.tryParse(rate.value.text) ??
  //                                 tempProduct!.value.retailPrice;
  //
  //                             purchaseOrder.purchaseOrder.value.items.add(
  //                               PurchaseOrderProduct(
  //                                 name: name.value.text.obs,
  //                                 qty: int.parse(qty.value.text).obs,
  //                                 stock: tempProduct!.value.stock.obs,
  //                                 rate:
  //                                     (double.tryParse(rate.value.text) ??
  //                                             tempProduct!.value.retailPrice)
  //                                         .obs,
  //                                 discount: double.parse(disc.value.text).obs,
  //                                 total:
  //                                     (double.parse(total.value.text) -
  //                                             double.parse(disc.value.text))
  //                                         .obs,
  //                               ),
  //                             );
  //                             purchaseOrder.calculateSummary(
  //                               wo: widget.isPods || widget.isSnacks,
  //                             );
  //                             purchaseOrder.purchaseOrder.refresh();
  //                             Get.back();
  //                           }
  //                         },
  //                         child: Text(
  //                           'Save',
  //                           style: const TextStyle(
  //                             color: Colors.white,
  //                             fontSize: 22,
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   SizedBox(height: 10),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         );
  //       },
  //     ),
  //     backgroundColor: Colors.white,
  //     isDismissible: true,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.only(
  //         topRight: Radius.circular(20),
  //         topLeft: Radius.circular(20),
  //       ),
  //     ),
  //     enableDrag: false, // Disables dragging to dismiss the bottom sheet.
  //   );
  // }
}
