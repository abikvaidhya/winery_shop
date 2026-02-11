import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/dealer.dart';
import '../models/expense.dart' as model_expenses;
import '../controllers/assets.dart' as controller_assets;
import '../controllers/dealer.dart' as controller_dealer;
import '../screens/home.dart';

class Assets extends StatefulWidget {
  const Assets({super.key, this.isFixed = false});

  final bool isFixed;

  @override
  State<Assets> createState() => _AssetsState();
}

class _AssetsState extends State<Assets> {
  final _formKey = GlobalKey<FormState>();
  final FocusNode _focusNode = FocusNode();
  controller_assets.Assets assets = Get.put(controller_assets.Assets());
  controller_dealer.Dealer dealer = Get.put(controller_dealer.Dealer());

  @override
  void dispose() {
    super.dispose();
    Get.delete<controller_assets.Assets>();
    Get.delete<controller_dealer.Dealer>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text((widget.isFixed) ? 'Fixed Assets' : 'Current Assets'),
        centerTitle: true,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                if (assets.expense.items.isNotEmpty) {
                  assets.isFixed(widget.isFixed);
                  await assets
                      .postAssetPurchase()
                      .then((e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Asset(s) summary posted!'),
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
                } else {
                  debugPrint('>> ${assets.dealer.value.text}');
                }
              },
              child: Text('Save'),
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
                            padding: EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 5,
                            ),
                            child: Autocomplete<Dealer>(
                              focusNode: _focusNode,
                              textEditingController: assets.dealer.value,
                              optionsBuilder:
                                  (TextEditingValue textEditingValue) {
                                    if (textEditingValue.text == '') {
                                      return const Iterable<Dealer>.empty();
                                    }
                                    return dealer.filteredDealers.where((
                                      Dealer dealer,
                                    ) {
                                      return (dealer.name
                                          .toLowerCase()
                                          .contains(
                                            textEditingValue.text.toLowerCase(),
                                          ));
                                    });
                                  },
                              displayStringForOption: (Dealer dealer) =>
                                  dealer.name,
                              onSelected: (Dealer selection) {
                                assets.expense.dealer = selection.name;
                                debugPrint(
                                  'You just selected ${selection.name}',
                                );
                              },
                            ),
                          ),
                        ),

                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.brown),
                            ),
                            child: Obx(
                              () => TextFormField(
                                keyboardType: TextInputType.text,
                                controller: assets.bill.value,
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
                                validator: (v) {
                                  if (v!.trim().isEmpty) {
                                    return 'Bill number cannot be empty!';
                                  }
                                  return null;
                                },
                              ),
                            ),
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
                                Expanded(
                                  child: Obx(
                                    () => ListView.builder(
                                      itemCount: assets.expense.items.length,
                                      shrinkWrap: true,
                                      physics: AlwaysScrollableScrollPhysics(),
                                      itemBuilder:
                                          (BuildContext context, int index) {
                                            return ListTile(
                                              leading: IconButton(
                                                icon: Icon(Icons.delete),
                                                onPressed: () {
                                                  assets.expense.items.removeAt(
                                                    index,
                                                  );
                                                },
                                              ),
                                              title: Text(
                                                assets
                                                    .expense
                                                    .items[index]
                                                    .name,
                                                style: TextStyle(fontSize: 18),
                                              ),
                                              subtitle: Text(
                                                '${assets.expense.items[index].rate.toStringAsFixed(2)} (x${assets.expense.items[index].qty.toString()})',
                                              ),
                                              trailing: Text(
                                                assets
                                                    .expense
                                                    .items[index]
                                                    .total
                                                    .toStringAsFixed(2),
                                                style: TextStyle(fontSize: 18),
                                              ),
                                            );
                                          },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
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
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                            decimal: true,
                                            signed: false,
                                          ),
                                      controller: assets.grossTotal.value,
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
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                            decimal: true,
                                            signed: false,
                                          ),
                                      controller: assets.totalDiscount.value,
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
                                          assets.calculateSummary(),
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
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                            decimal: true,
                                            signed: false,
                                          ),
                                      controller:
                                          assets.totalDiscountAmount.value,
                                      textInputAction: TextInputAction.next,
                                      readOnly: true,
                                      onTap: assets.calculateSummary,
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
                                      controller: assets.roundOff.value,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (v) =>
                                          assets.calculateSummary(),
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
                                      onTap: assets.calculateSummary,
                                      keyboardType: TextInputType.number,
                                      controller: assets.netTotal.value,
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

                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 15,
                                      horizontal: 30,
                                    ),
                                  ),
                                  onPressed: assets.calculateSummary,
                                  child: Text(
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
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  displayBottomSheet() {
    final formKey = GlobalKey<FormState>();
    Rx<TextEditingController> name = TextEditingController().obs,
        qty = TextEditingController().obs,
        rate = TextEditingController().obs,
        disc = TextEditingController(text: '0.0').obs,
        total = TextEditingController().obs;

    controller_assets.Assets expenses = Get.find<controller_assets.Assets>();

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
                      Text('Asset detail', style: TextStyle(fontSize: 20)),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: TextFormField(
                          controller: name.value,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: 'Yonex Stapler',
                            labelText: 'Name',
                            hintStyle: TextStyle(fontStyle: FontStyle.italic),
                            contentPadding: EdgeInsets.all(15),
                            border: InputBorder.none,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter item name!';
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
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
                          controller: qty.value,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: '2',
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
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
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
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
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
                              if (formKey.currentState!.validate()) {
                                model_expenses.ExpenseProduct item =
                                    model_expenses.ExpenseProduct(
                                      name: name.value.text,
                                      qty: (double.parse(qty.value.text)),
                                      rate: (double.parse(rate.value.text)),
                                      discount: (double.parse(disc.value.text)),
                                      total: (double.parse(total.value.text)),
                                    );
                                expenses.expense.items.add(item);
                                expenses.calculateSummary();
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
