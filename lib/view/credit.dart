import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/models/cart.dart';
import '../controllers/account.dart' as controller_account;
import '../controllers/inventory.dart';
import '../misc/custom_theme_data.dart';
import '../misc/enums.dart';
import '../models/sales_order.dart';
import '../models/product.dart' as model_product;
import '../controllers/credit.dart' as controller_credit;
import '../controllers/sales_order.dart' as controller_sales_order;
import 'components/pop_up_components.dart';

class Credit extends StatefulWidget {
  const Credit({super.key, required this.creditOrder});

  final SalesOrder creditOrder;

  @override
  State<Credit> createState() => _CreditState();
}

class _CreditState extends State<Credit> {
  controller_account.Account account = Get.find<controller_account.Account>();
  final controller_credit.Credit _credit = Get.put(controller_credit.Credit());
  final Inventory inventory = Get.find<Inventory>();
  final controller_sales_order.SalesOrder _salesOrder =
      Get.find<controller_sales_order.SalesOrder>();

  @override
  void initState() {
    super.initState();
    _credit.assignProducts(creditOrder: widget.creditOrder);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<controller_credit.Credit>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Row(
            children: [
              Expanded(
                child: Card(
                  elevation: 10,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  margin: EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Obx(
                      () => Column(
                        spacing: 20,
                        children: [
                          // header
                          Obx(
                            () => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  spacing: 20,
                                  children: [
                                    IconButton(
                                      onPressed: Get.back,
                                      icon: Icon(CupertinoIcons.back),
                                    ),
                                    Text(
                                      'Credited to: ${_credit.creditOrder.value.customerDetail}',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Total products: ${_credit.creditOrder.value.products.length} (${_credit.totalItem})',
                                  style: TextStyle(fontSize: 20),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add),
                                  onPressed: _displayBottomSheet,
                                ),
                              ],
                            ),
                          ),

                          ListView.separated(
                            shrinkWrap: true,
                            itemCount: _credit.products.length,
                            physics: AlwaysScrollableScrollPhysics(),
                            itemBuilder: (BuildContext context, int index) {
                              return Obx(
                                () => ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  style: ListTileStyle.list,
                                  minVerticalPadding: 20,
                                  tileColor: Colors.brown.shade100,
                                  leading: IconButton(
                                    onPressed: () =>
                                        _credit.removeProduct(index: index),
                                    icon: Icon(
                                      Icons.delete,
                                      color: Colors.red.shade400,
                                    ),
                                  ),
                                  title: Text(
                                    _credit.products[index].name,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${_credit.products[index].mrp} per unit',
                                  ),
                                  trailing: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          _credit.products[index].qty++;
                                          _credit.summarize();
                                        },
                                        icon: Icon(
                                          Icons.add_circle_outline_outlined,
                                        ),
                                      ),
                                      Obx(
                                        () => Text(
                                          _credit.products[index].qty
                                              .toString(),
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          if (_credit.products[index].qty > 1) {
                                            _credit.products[index].qty--;
                                            _credit.summarize();
                                          }
                                        },
                                        icon: Icon(Icons.remove_circle_outline),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    SizedBox(height: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                margin: EdgeInsets.all(10),
                child: Container(
                  padding: const EdgeInsets.all(20.0),
                  width: 400,
                  child: Column(
                    spacing: 20,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            spacing: 20,
                            children: [
                              // QR
                              if (!account.userRole.value.customer)
                                IconButton(
                                  onPressed: PopUpComponents().showQR,
                                  icon: Icon(Icons.qr_code),
                                ),
                              Text(
                                'Total amount',
                                style: TextStyle(fontSize: 18),
                              ),
                            ],
                          ),
                          Obx(
                            () => Text(
                              'Rs. ${_credit.creditOrder.value.netTotal.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // remarks/payment section
                      Expanded(
                        child: Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.end,
                            spacing: 20,
                            children: [
                              Obx(
                                () => RadioGroup<Remarks>(
                                  groupValue: _salesOrder.payment.value,
                                  onChanged: (Remarks? value) {
                                    _salesOrder.payment(value);
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Remarks',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      ListTile(
                                        title: const Text('Cash'),
                                        leading: Radio<Remarks>(
                                          value: Remarks.cash,
                                        ),
                                      ),
                                      ListTile(
                                        title: const Text('FonePay'),
                                        leading: Radio<Remarks>(
                                          value: Remarks.fonepay,
                                        ),
                                      ),
                                      ListTile(
                                        title: TextFormField(
                                          maxLength: 15,
                                          readOnly:
                                              _salesOrder.payment.value !=
                                              Remarks.others,
                                          controller: _salesOrder
                                              .remarksController
                                              .value,
                                          onTap: () {
                                            _salesOrder.remarksController.value
                                                .clear();
                                            _salesOrder.payment(Remarks.others);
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
                            ],
                          ),
                        ),
                      ),

                      Spacer(),

                      // save credit
                      if (!_credit.creditOrder.value.paid)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Obx(
                              () => (_credit.processing.value)
                                  ? Center(child: CircularProgressIndicator())
                                  : ElevatedButton(
                                      onPressed: () {
                                        _credit
                                            .updateCredit()
                                            .then((response) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: const Text(
                                                    'Credit order updated!',
                                                  ),
                                                ),
                                              );
                                              Get.back();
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
                                      },
                                      child: Row(
                                        spacing: 10,
                                        children: [
                                          Icon(Icons.save),
                                          Text(
                                            'Save',
                                            style: CustomThemeData
                                                .appThemeData
                                                .textTheme
                                                .labelSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                            ),

                            // migrate credit to sales order
                            Obx(
                              () => (_salesOrder.processing.value)
                                  ? Center(child: CircularProgressIndicator())
                                  : ElevatedButton(
                                      onPressed: _confirmSalesOrder,
                                      child: Row(
                                        spacing: 10,
                                        children: [
                                          Icon(
                                            Icons.done_all,
                                            color: Colors.green,
                                          ),
                                          Text(
                                            'Complete Order',
                                            style: CustomThemeData
                                                .appThemeData
                                                .textTheme
                                                .labelSmall!
                                                .copyWith(color: Colors.green),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_credit.creditOrder.value.paid)
            Container(
              height: MediaQuery.sizeOf(context).height,
              width: MediaQuery.sizeOf(context).width,
              color: Colors.transparent,
            ),
        ],
      ),
    );
  }

  // bottom sheet for new credit cart item
  _displayBottomSheet() {
    final formKey = GlobalKey<FormState>();
    FocusNode focusNode = FocusNode();
    Rx<TextEditingController> name = TextEditingController().obs,
        qty = TextEditingController().obs,
        rate = TextEditingController().obs,
        total = TextEditingController().obs;

    Rx<model_product.Product?> tempProduct = null.obs;

    Get.bottomSheet(
      Form(
        key: formKey,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          width: 600,
          decoration: BoxDecoration(
            color: Colors.brown.shade100,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              spacing: 20,
              children: [
                Text('ITEM', style: TextStyle(fontSize: 22)),
                // item name
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.brown),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  child: Obx(
                    () => Autocomplete<model_product.Product>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text == '') {
                          return const Iterable<model_product.Product>.empty();
                        }
                        return inventory.productBox.values.where((
                          model_product.Product product,
                        ) {
                          return (product.name.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          ));
                        });
                      },
                      displayStringForOption: (model_product.Product product) =>
                          '${product.name} ${product.unitAmount} ${product.unit}',
                      onSelected: (model_product.Product selection) {
                        tempProduct = selection.obs;
                        name.value.text = selection.name;
                        qty.value.text = '0';
                        rate.value.text = selection.mrp.toStringAsFixed(2);
                      },
                      focusNode: focusNode,
                      textEditingController: name.value,
                    ),
                  ),
                ),

                Row(
                  spacing: 10,
                  children: [
                    // item quantity
                    Expanded(
                      child: Container(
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
                    ),

                    // mrp
                    Expanded(
                      flex: 2,
                      child: Container(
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
                    ),

                    // total amount (auto calculated)
                    Expanded(
                      flex: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            onTap: () {
                              if (rate.value.text.isNotEmpty &&
                                  qty.value.text.isNotEmpty) {
                                double tempTotal =
                                    (double.parse(rate.value.text) *
                                    double.parse(qty.value.text));

                                total.value.text = tempTotal.toStringAsFixed(2);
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
                    ),
                  ],
                ),

                // action buttons
                Row(
                  spacing: 10,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // cancel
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

                    // save added item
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
                            tempProduct.value != null) {
                          tempProduct.value!.qty = int.parse(qty.value.text);

                          _credit.addProduct(product: tempProduct.value!);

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
                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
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

  // dialogue box for order completion
  _confirmSalesOrder() {
    Get.defaultDialog(
      title: "Complete Order?",
      middleText:
          "Select 'Confirm' to complete the payment for the credit order.",
      textConfirm: "Confirm",
      textCancel: "Cancel",
      barrierDismissible: true,
      radius: 15,
      onConfirm: () async {
        // temporary credit cart instance
        Cart creditCart = Cart(
          products: _credit.products,
          grossTotal: _credit.creditOrder.value.grossTotal.obs,
          total: _credit.creditOrder.value.total.obs,
          netTotal: _credit.creditOrder.value.netTotal.obs,
          discount: 0.0.obs,
          discountAmount: 0.0.obs,
          vatAmount: 0.0.obs,
        );
        _salesOrder.remarksController.value.text = Remarks.credit.name;
        _salesOrder.payment(Remarks.credit);
        _salesOrder.typeController.value.text = 'store';

        await _salesOrder
            .confirmOrder(cart: creditCart, isCreditClearance: true)
            .then((response) async {
              await _credit
                  .updateCredit(clearCredit: true)
                  .then((resp) {
                    if (!resp) {
                      throw 'Could not update credit status in credit history!';
                    }
                  })
                  .catchError((e) => throw e);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Order completed, credit cleared!'),
                ),
              );
            })
            .catchError((e) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Error! ${e.toString()}')));
            });
        Get.back();
        Get.back();
      },
    );
  }
}
