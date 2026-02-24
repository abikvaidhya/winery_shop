import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/account.dart';
import '../models/expense.dart' as model_expenses;
import '../controllers/expense.dart' as controller_expense;
import '../controllers/dealer.dart' as controller_dealer;
import '../screens/home.dart';

class Expense extends StatefulWidget {
  const Expense({super.key});

  @override
  State<Expense> createState() => _ExpenseState();
}

class _ExpenseState extends State<Expense> {
  final _formKey = GlobalKey<FormState>();
  controller_expense.Expense expense = Get.put(controller_expense.Expense());
  controller_dealer.Dealer dealer = Get.put(controller_dealer.Dealer());
  Account account = Get.find<Account>();

  @override
  void dispose() {
    super.dispose();
    Get.delete<controller_expense.Expense>();
    Get.delete<controller_dealer.Dealer>();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Row(
        // spacing: 10,
        children: [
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
                  spacing: 20,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        if (account.isMobile.value)
                          IconButton(
                            onPressed: Get.back,
                            icon: Icon(CupertinoIcons.back),
                          ),
                        Text(
                          'EXPENSE',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            // color: Colors.grey,
                          ),
                        ),
                      ],
                    ),

                    // Vendor/Store name
                    Row(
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
                            child: Obx(
                              () => TextFormField(
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  labelText: 'Vendor Name',
                                ),
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.done,
                                controller: expense.dealer.value,
                                validator: (String? val) {
                                  if (val == null ||
                                      val.isEmpty ||
                                      !val.isAlphabetOnly) {
                                    return "Please enter a valid vendor name!";
                                  } else {
                                    return null;
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // item list
                    Expanded(
                      child: Column(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                spacing: 20,
                                children: [
                                  Icon(
                                    CupertinoIcons.list_dash,
                                    color: Colors.grey,
                                  ),
                                  Text(
                                    'ITEM LIST',
                                    style: TextStyle(
                                      // fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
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
                                itemCount: expense.expense.items.length,
                                shrinkWrap: true,
                                physics: AlwaysScrollableScrollPhysics(),
                                itemBuilder: (BuildContext context, int index) {
                                  return ListTile(
                                    leading: IconButton(
                                      icon: Icon(Icons.delete),
                                      onPressed: () {
                                        expense.expense.items.removeAt(index);
                                      },
                                    ),
                                    title: Text(
                                      expense.expense.items[index].name,
                                      style: TextStyle(fontSize: 18),
                                    ),
                                    subtitle: Text(
                                      '${expense.expense.items[index].rate.toStringAsFixed(2)} (x${expense.expense.items[index].qty.toString()})',
                                    ),
                                    trailing: Text(
                                      expense.expense.items[index].total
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
                  ],
                ),
              ),
            ),
          ),

          // summary part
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
                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SUMMARY',
                        style: TextStyle(
                          // fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),

                      // bill/ID number
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            keyboardType: TextInputType.text,
                            controller: expense.bill.value,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Bill No',
                              hintText: 'dec_24_2026',
                              hintStyle: TextStyle(fontStyle: FontStyle.italic),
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

                      Spacer(),

                      // gross total
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                              signed: false,
                            ),
                            controller: expense.grossTotal.value,
                            textInputAction: TextInputAction.next,
                            readOnly: true,
                            decoration: InputDecoration(
                              // hintText: '34567.45',
                              labelText: 'Gross Total',
                              hintStyle: TextStyle(fontStyle: FontStyle.italic),
                              contentPadding: EdgeInsets.all(15),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),

                      // disc %
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                              signed: false,
                            ),
                            controller: expense.totalDiscount.value,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Discount (%)',
                              hintText: '2.5',
                              hintStyle: TextStyle(fontStyle: FontStyle.italic),
                              contentPadding: EdgeInsets.all(15),
                              border: InputBorder.none,
                            ),
                            onFieldSubmitted: (v) => expense.calculateSummary(),
                          ),
                        ),
                      ),

                      // disc amount
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                              signed: false,
                            ),
                            controller: expense.totalDiscountAmount.value,
                            textInputAction: TextInputAction.next,
                            readOnly: true,
                            onTap: expense.calculateSummary,
                            decoration: InputDecoration(
                              labelText: 'Discount Amount',
                              hintText: '345',
                              hintStyle: TextStyle(fontStyle: FontStyle.italic),
                              contentPadding: EdgeInsets.all(15),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),

                      // round off
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            keyboardType: TextInputType.number,
                            controller: expense.roundOff.value,
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (v) => expense.calculateSummary(),
                            decoration: InputDecoration(
                              labelText: 'Round Off',
                              hintText: '265.7',
                              hintStyle: TextStyle(fontStyle: FontStyle.italic),
                              contentPadding: EdgeInsets.all(15),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),

                      // net total
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Obx(
                          () => TextFormField(
                            onTap: expense.calculateSummary,
                            keyboardType: TextInputType.number,
                            controller: expense.netTotal.value,
                            textInputAction: TextInputAction.done,
                            readOnly: true,
                            decoration: InputDecoration(
                              // hintText: '46500.00',
                              labelText: 'Net Total',
                              hintStyle: TextStyle(fontStyle: FontStyle.italic),
                              contentPadding: EdgeInsets.all(15),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),

                      // action buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 20,
                        children: (expense.processing.value)
                            ? [CircularProgressIndicator()]
                            : [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 15,
                                      horizontal: 30,
                                    ),
                                  ),
                                  onPressed: expense.calculateSummary,
                                  child: Text(
                                    'Summarize',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontSize: 22,
                                    ),
                                  ),
                                ),

                                ElevatedButton(
                                  onPressed: () async {
                                    if (expense.expense.items.isNotEmpty) {
                                      await expense
                                          .postExpense()
                                          .then((e) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: const Text(
                                                  'Expense(s) summary posted!',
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
                                    } else {
                                      debugPrint(
                                        '>> ${expense.dealer.value.text}',
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 15,
                                      horizontal: 30,
                                    ),
                                  ),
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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

    controller_expense.Expense expenses =
        Get.find<controller_expense.Expense>();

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
                                // expenses.expense.refresh();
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
