import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inventory.dart' as controller_inventory;
import '../controllers/product.dart';
import '../models/dealer.dart';
import '../models/product.dart' as model_product;
import '../controllers/purchase_order.dart' as controller_purchase_order;
import '../controllers/dealer.dart' as controller_dealer;
import '../screens/home.dart';

class PurchaseOrder extends StatefulWidget {
  const PurchaseOrder({super.key});

  @override
  State<PurchaseOrder> createState() => _PurchaseOrderState();
}

class _PurchaseOrderState extends State<PurchaseOrder> {
  final _formKey = GlobalKey<FormState>();
  Product product = Get.find<Product>();
  controller_purchase_order.PurchaseOrder purchaseOrder = Get.put(
    controller_purchase_order.PurchaseOrder(),
  );
  controller_dealer.Dealer dealer = Get.put(controller_dealer.Dealer());
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
  );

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
        title: Text('Purchase Order'),
        centerTitle: true,
        actions: [Icon(Icons.history)],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 30,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
              ),
              onPressed: () async {
                if (purchaseOrder.expense.value.items.isNotEmpty) {
                  await purchaseOrder
                      .postSummary()
                      .then((e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Order summary posted!'),
                          ),
                        );
                        Get.offAll(() => Home());
                      })
                      .catchError((e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Error posting summary!'),
                          ),
                        );
                      });
                }
              },
              icon: Icon(Icons.save, color: Colors.white, size: 24),
              label: Text(
                'Save',
                style: const TextStyle(color: Colors.white, fontSize: 22),
              ),
            ),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
              ),
              onPressed: purchaseOrder.calculateSummary,
              icon: Icon(
                Icons.calculate_outlined,
                color: Colors.white,
                size: 24,
              ),
              label: Text(
                'Summarize',
                style: const TextStyle(color: Colors.white, fontSize: 22),
              ),
            ),
          ],
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: Column(
                  spacing: 20,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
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
                                          .expense
                                          .value
                                          .dealer
                                          .value
                                          .isEmpty
                                      ? null
                                      : purchaseOrder
                                            .expense
                                            .value
                                            .dealer
                                            .value,
                                  padding: EdgeInsets.symmetric(horizontal: 15),
                                  isExpanded: false,
                                  hint: Text(
                                    'Select vendor',
                                    style: TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  items: dealer.dealers.map((Dealer dealer) {
                                    return DropdownMenuItem(
                                      value: dealer.name,
                                      child: Text(dealer.name),
                                    );
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    purchaseOrder.expense.value.dealer(
                                      newValue,
                                    );
                                    debugPrint(
                                      '>> selected vendor: ${purchaseOrder.expense.value.dealer.value}',
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),

                        Expanded(
                          child: Column(
                            spacing: 10,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.brown),
                                ),
                                child: Obx(
                                  () => TextFormField(
                                    keyboardType: TextInputType.number,
                                    controller: purchaseOrder.bill.value,
                                    textInputAction: TextInputAction.next,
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
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.brown),
                                ),
                                child: Obx(
                                  () => TextFormField(
                                    keyboardType: TextInputType.number,
                                    controller: purchaseOrder.cheque.value,
                                    textInputAction: TextInputAction.next,
                                    decoration: InputDecoration(
                                      labelText: 'Cheque Number',
                                      hintText: '4535345...',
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
                        ),
                      ],
                    ),

                    Expanded(
                      child: Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              spacing: 10,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Item list',
                                      style: TextStyle(fontSize: 20),
                                    ),
                                    IconButton(
                                      onPressed: displayBottomSheet,
                                      icon: Icon(Icons.add),
                                    ),
                                  ],
                                ),
                                Obx(
                                  () => ListView.builder(
                                    itemCount: purchaseOrder
                                        .expense
                                        .value
                                        .items
                                        .length,
                                    shrinkWrap: true,
                                    physics: AlwaysScrollableScrollPhysics(),
                                    itemBuilder: (BuildContext context, int index) {
                                      return ListTile(
                                        leading: IconButton(
                                          icon: Icon(Icons.delete),
                                          onPressed: () {
                                            purchaseOrder.expense.value.items
                                                .removeAt(index);
                                          },
                                        ),
                                        title: Text(
                                          purchaseOrder
                                              .expense
                                              .value
                                              .items[index]
                                              .name,
                                          style: TextStyle(fontSize: 18),
                                        ),
                                        subtitle: Text(
                                          '${purchaseOrder.expense.value.items[index].retailPrice.toStringAsFixed(2)} (x${purchaseOrder.expense.value.items[index].qty.toString()})',
                                        ),
                                        trailing: Text(
                                          (purchaseOrder
                                                      .expense
                                                      .value
                                                      .items[index]
                                                      .retailPrice *
                                                  purchaseOrder
                                                      .expense
                                                      .value
                                                      .items[index]
                                                      .qty)
                                              .toStringAsFixed(2),
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                spacing: 10,
                                children: [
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

                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        keyboardType: TextInputType.number,
                                        controller:
                                            purchaseOrder.totalDiscount.value,
                                        textInputAction: TextInputAction.next,
                                        decoration: InputDecoration(
                                          labelText: 'Discount (%)',
                                          hintText: '2.5',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          contentPadding: EdgeInsets.all(15),
                                          border: InputBorder.none,
                                        ),
                                        onFieldSubmitted: (v) =>
                                            purchaseOrder.calculateSummary,
                                      ),
                                    ),
                                  ),

                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        keyboardType: TextInputType.number,
                                        controller: purchaseOrder
                                            .totalDiscountAmount
                                            .value,
                                        textInputAction: TextInputAction.next,
                                        readOnly: true,
                                        onTap: purchaseOrder.calculateSummary,
                                        decoration: InputDecoration(
                                          labelText: 'Discount Amount',
                                          hintText: '345',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          contentPadding: EdgeInsets.all(15),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),

                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        keyboardType: TextInputType.number,
                                        controller:
                                            purchaseOrder.vatAmount.value,
                                        textInputAction: TextInputAction.next,
                                        onFieldSubmitted: (v) =>
                                            purchaseOrder.calculateSummary,
                                        decoration: InputDecoration(
                                          hintText: '125.5',
                                          labelText: 'VAT (13%)',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          contentPadding: EdgeInsets.all(15),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),

                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        keyboardType: TextInputType.number,
                                        controller:
                                            purchaseOrder.roundOff.value,
                                        textInputAction: TextInputAction.next,
                                        onFieldSubmitted: (v) =>
                                            purchaseOrder.calculateSummary,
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

                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        onTap: purchaseOrder.calculateSummary,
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
            // SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  displayBottomSheet() {
    final formKey = GlobalKey<FormState>();
    FocusNode focusNode = FocusNode();
    Rx<TextEditingController> name = TextEditingController().obs,
        qty = TextEditingController().obs,
        rate = TextEditingController().obs,
        disc = TextEditingController(text: '0.0').obs,
        total = TextEditingController().obs;

    controller_purchase_order.PurchaseOrder expenses = Get.put(
      controller_purchase_order.PurchaseOrder(),
    );
    model_product.Product? tempProduct;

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
                      Text('Item detail', style: TextStyle(fontSize: 20)),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 5,
                        ),
                        child: Autocomplete<model_product.Product>(
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text == '') {
                              return const Iterable<
                                model_product.Product
                              >.empty();
                            }
                            return product.allProducts.where((
                              model_product.Product product,
                            ) {
                              return (product.name.toLowerCase().contains(
                                textEditingValue.text.toLowerCase(),
                              ));
                            });
                          },
                          displayStringForOption:
                              (model_product.Product product) => product.name,
                          onSelected: (model_product.Product selection) {
                            tempProduct = selection;
                            name.value.text = selection.name;
                            rate.value.text = selection.retailPrice
                                .toStringAsFixed(2);
                            debugPrint('You just selected ${selection.name}');
                          },
                          focusNode: focusNode,
                          textEditingController: name.value,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          controller: qty.value,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: '24',
                            labelText: 'Quantity',
                            hintStyle: TextStyle(fontStyle: FontStyle.italic),
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter quantity!';
                            }
                            return null;
                          },
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          controller: rate.value,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: '349.93',
                            labelText: 'Rate',
                            hintStyle: TextStyle(fontStyle: FontStyle.italic),
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter rate for the item!';
                            }
                            return null;
                          },
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: TextFormField(
                          keyboardType: TextInputType.number,
                          controller: disc.value,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: '2.3',
                            labelText: 'Discount',
                            hintStyle: TextStyle(fontStyle: FontStyle.italic),
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            onTap: () {
                              if (rate.value.text.isNotEmpty &&
                                  qty.value.text.isNotEmpty) {
                                total.value.text =
                                    (double.parse(rate.value.text) *
                                            double.parse(qty.value.text))
                                        .toString();
                              }
                            },
                            readOnly: true,
                            keyboardType: TextInputType.number,
                            controller: total.value,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              hintText: '20995.8',
                              labelText: 'Total',
                              hintStyle: TextStyle(fontStyle: FontStyle.italic),
                              contentPadding: EdgeInsets.all(15),
                              border: InputBorder.none,
                            ),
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
                              name.value.clear();
                              qty.value.clear();
                              rate.value.clear();
                              disc.value.clear();
                              total.value.clear();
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
                            onPressed: () {
                              if (formKey.currentState!.validate() &&
                                  tempProduct != null) {
                                tempProduct!.stock =
                                    int.tryParse(qty.value.text) ??
                                    tempProduct!.stock;
                                tempProduct!.retailPrice =
                                    double.tryParse(rate.value.text) ??
                                    tempProduct!.retailPrice;

                                expenses.expense.value.items.add(tempProduct!);
                                expenses.calculateSummary();
                                expenses.expense.refresh();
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
