import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/models/dealer.dart';
import 'package:winery_shop/models/expense.dart' as model_expense;
import 'package:winery_shop/controllers/expenses.dart' as controller_expense;
import 'package:winery_shop/controllers/dealer.dart' as controller_dealer;

class Expense extends StatefulWidget {
  const Expense({super.key});

  @override
  State<Expense> createState() => _ExpenseState();
}

class _ExpenseState extends State<Expense> {
  final _formKey = GlobalKey<FormState>();
  controller_expense.Expense expense = Get.put(controller_expense.Expense());
  controller_dealer.Dealer dealer = Get.put(controller_dealer.Dealer());

  @override
  void dispose() {
    super.dispose();
    Get.delete<controller_expense.Expense>();
    Get.delete<controller_dealer.Dealer>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expenses'),
        centerTitle: true,
        actions: [Icon(Icons.history)],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () async {
                if (expense.expense.value.items.isNotEmpty) {
                  await expense
                      .postSummary()
                      .then((e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Order summary posted!'),
                          ),
                        );
                        Get.back();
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
                            child: DropdownButtonHideUnderline(
                              child: Obx(
                                () => DropdownButton(
                                  value: expense.dealer.value.text.isEmpty
                                      ? null
                                      : expense.dealer.value.text,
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
                                    expense.dealer.value.text = newValue!;
                                    expense.expense.value.dealer(
                                      expense.dealer.value.text,
                                    );
                                    debugPrint(
                                      '>> selected vendor: ${expense.dealer.value.text}',
                                    );
                                    expense.dealer.refresh();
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
                                    controller: expense.bill.value,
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
                                    controller: expense.cheque.value,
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
                                    itemCount:
                                        expense.expense.value.items.length,
                                    shrinkWrap: true,
                                    physics: AlwaysScrollableScrollPhysics(),
                                    itemBuilder: (BuildContext context, int index) {
                                      return ListTile(
                                        leading: IconButton(
                                          icon: Icon(Icons.delete),
                                          onPressed: () {
                                            expense.expense.value.items
                                                .removeAt(index);
                                          },
                                        ),
                                        title: Text(
                                          expense
                                              .expense
                                              .value
                                              .items[index]
                                              .name
                                              .value,
                                          style: TextStyle(fontSize: 18),
                                        ),
                                        subtitle: Text(
                                          '${expense.expense.value.items[index].rate.toStringAsFixed(2)} (x${expense.expense.value.items[index].qty.toString()})',
                                        ),
                                        trailing: Text(
                                          expense
                                              .expense
                                              .value
                                              .items[index]
                                              .total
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
                                      controller: expense.grossTotal.value,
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
                                      controller: expense.totalDiscount.value,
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
                                          expense.calculateSummary,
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
                                          expense.totalDiscountAmount.value,
                                      textInputAction: TextInputAction.next,
                                      readOnly: true,
                                      onTap: expense.calculateSummary,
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
                                      controller: expense.vatAmount.value,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (v) =>
                                          expense.calculateSummary,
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
                                      controller: expense.roundOff.value,
                                      textInputAction: TextInputAction.next,
                                      onFieldSubmitted: (v) =>
                                          expense.calculateSummary,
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
                                      onTap: expense.calculateSummary,
                                      keyboardType: TextInputType.number,
                                      controller: expense.grossTotal.value,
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
                                  onPressed: expense.calculateSummary,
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

    controller_expense.Expense expenses = Get.put(controller_expense.Expense());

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
                            hintText: 'Barahsinghe Pilsner 650ml',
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
                              if (formKey.currentState!.validate()) {
                                model_expense.ExpenseProduct
                                item = model_expense.ExpenseProduct(
                                  name: name.value.text.obs,
                                  qty: (int.parse(qty.value.text)).obs,
                                  rate: (double.parse(rate.value.text)).obs,
                                  discount: (double.parse(disc.value.text)).obs,
                                  total: (double.parse(total.value.text)).obs,
                                );
                                expenses.expense.value.items.add(item);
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
