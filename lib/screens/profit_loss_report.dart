import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profit_loss_report.dart' as controller_pl;
import '../screens/purchase_order.dart';

class ProfitLossReport extends StatefulWidget {
  const ProfitLossReport({super.key});

  @override
  State<ProfitLossReport> createState() => _ProfitLossReportState();
}

class _ProfitLossReportState extends State<ProfitLossReport> {
  controller_pl.ProfitLossReport profitLossReport = Get.put(
    controller_pl.ProfitLossReport(),
  );

  show() async {
    await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025, 9, 1),
          lastDate: DateTime.now(),
          currentDate: DateTime.now(),
          saveText: 'Done',
        )
        .then((result) {
          if (result != null) {
            profitLossReport.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
            );
            profitLossReport.dateRange.value = result;
            profitLossReport.createSummary();
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profit/Loss Statement'),
        centerTitle: true,

        actions: [
          IconButton(onPressed: show, icon: Icon(Icons.calendar_month)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header
              SizedBox(
                height: 160,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        margin: EdgeInsets.symmetric(horizontal: 10),
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Text('Days'),
                            Obx(
                              () => Text(
                                '${profitLossReport.dateRange.value.duration.inDays + 1}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        margin: EdgeInsets.symmetric(horizontal: 10),
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Text('Net Purchase'),
                            Obx(
                              () => (profitLossReport.loadingPurchase.value)
                                  ? Center(child: CircularProgressIndicator())
                                  : Text(
                                      'Rs. ${profitLossReport.netPurchase.toStringAsFixed(2)}',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        margin: EdgeInsets.symmetric(horizontal: 10),
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Text('Net Expenses'),
                            Obx(
                              () => (profitLossReport.loadingExpenses.value)
                                  ? Center(child: CircularProgressIndicator())
                                  : Text(
                                      'Rs. ${profitLossReport.netExpense.toStringAsFixed(2)}',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        margin: EdgeInsets.symmetric(horizontal: 10),
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Text('Net Sales'),
                            Obx(
                              () => (profitLossReport.loadingSales.value)
                                  ? Center(child: CircularProgressIndicator())
                                  : Text(
                                      'Rs. ${profitLossReport.netSales.value.toStringAsFixed(2)}',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        margin: EdgeInsets.symmetric(horizontal: 10),
                        height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Text('Net Profit'),
                            Obx(
                              () => Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 5,
                                children: [
                                  Text(
                                    profitLossReport.netProfit.value
                                        .toStringAsFixed(2),
                                    style: TextStyle(
                                      color:
                                          (profitLossReport.netProfit.value
                                              .isLowerThan(1000))
                                          ? Colors.red
                                          : Colors.green,
                                    ),
                                  ),
                                  Icon(
                                    (profitLossReport.netProfit.value
                                            .isLowerThan(1000))
                                        ? Icons.arrow_drop_down_outlined
                                        : Icons.arrow_drop_up_outlined,
                                    color:
                                        (profitLossReport.netProfit.value
                                            .isLowerThan(1000))
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(indent: 20, endIndent: 20),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Purchase Orders',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Expenses',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Sales Order',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),

              Divider(indent: 50, endIndent: 50),

              // reports
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // purchase orders
                  Expanded(
                    child: Obx(
                      () => (profitLossReport.loadingPurchase.value)
                          ? Center(child: CircularProgressIndicator())
                          : ListView.separated(
                              physics: NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.only(bottom: 20),
                              itemCount: profitLossReport.purchaseOrders.length,
                              shrinkWrap: true,
                              itemBuilder: (BuildContext context, int index) {
                                return GestureDetector(
                                  onTap: () => Get.to(
                                    () => PurchaseOrder(
                                      purchaseOrder: profitLossReport
                                          .purchaseOrders[index],
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 10,
                                    children: [
                                      Text(
                                        'Bill number: ${profitLossReport.purchaseOrders[index].billNumber.value}',
                                        style: TextStyle(fontSize: 18),
                                      ),
                                      Text(
                                        profitLossReport
                                            .purchaseOrders[index]
                                            .dealer
                                            .value,
                                      ),
                                      Text(
                                        '${profitLossReport.purchaseOrders[index].items.length} item(s)',
                                      ),
                                      Text(
                                        'Net Total: Rs ${profitLossReport.purchaseOrders[index].netTotal.value}/-',
                                      ),
                                    ],
                                  ),
                                );
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                    return Divider(indent: 20, endIndent: 30);
                                  },
                            ),
                    ),
                  ),
                  // expenses
                  Expanded(
                    child: Obx(
                      () => (profitLossReport.loadingExpenses.value)
                          ? Center(child: CircularProgressIndicator())
                          : ListView.separated(
                              itemCount: profitLossReport.expenses.length,
                              shrinkWrap: true,
                              itemBuilder: (BuildContext context, int index) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dealer: ${profitLossReport.expenses[index].dealer.value}\nBill number: ${profitLossReport.expenses[index].billNumber.value}\nNet Total: Rs ${profitLossReport.expenses[index].netTotal.value}/-',
                                    ),
                                  ],
                                );
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                    return Divider(indent: 20, endIndent: 30);
                                  },
                            ),
                    ),
                  ),

                  // sales orders
                  Expanded(
                    child: Obx(
                      () => (profitLossReport.loadingSales.value)
                          ? Center(child: CircularProgressIndicator())
                          : ListView.separated(
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: profitLossReport.salesOrders.length,
                              itemBuilder: (BuildContext context, int orderIndex) {
                                return ListTile(
                                  minTileHeight: 50,
                                  title: Text(
                                    'Order number : ${profitLossReport.salesOrders[orderIndex].id}',
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 10,
                                    children: [
                                      Text(
                                        'Gross total : Rs. ${profitLossReport.salesOrders[orderIndex].grossTotal.toStringAsFixed(2)}\nNet total : Rs. ${profitLossReport.salesOrders[orderIndex].netTotal.toStringAsFixed(2)}\nProfit : Rs. ${(profitLossReport.salesOrders[orderIndex].netTotal - profitLossReport.salesOrders[orderIndex].grossTotal).toStringAsFixed(2)}/-',
                                      ),

                                      // ListView.builder(
                                      //   itemCount: profitLossReport
                                      //       .salesOrders[orderIndex]
                                      //       .products
                                      //       .keys
                                      //       .length,
                                      //   shrinkWrap: true,
                                      //   physics: NeverScrollableScrollPhysics(),
                                      //   itemBuilder:
                                      //       (BuildContext context, int productIndex) {
                                      //         return Text(
                                      //           '${productIndex + 1}. ${profitLossReport.salesOrders[orderIndex].products.keys.toList()[productIndex]} x ${profitLossReport.salesOrders[orderIndex].products[profitLossReport.salesOrders[orderIndex].products.keys.toList()[productIndex]]}',
                                      //         );
                                      //       },
                                      // ),
                                      Text(
                                        'Remarks : ${profitLossReport.salesOrders[orderIndex].remarks} | ${profitLossReport.salesOrders[orderIndex].type}',
                                      ),
                                    ],
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    spacing: 5,
                                    children: [
                                      Text(
                                        textAlign: TextAlign.center,
                                        '${(profitLossReport.salesOrders[orderIndex].createdAt).day}/${(profitLossReport.salesOrders[orderIndex].createdAt).month}/${(profitLossReport.salesOrders[orderIndex].createdAt).year}\n${(profitLossReport.salesOrders[orderIndex].createdAt).hour}:${(profitLossReport.salesOrders[orderIndex].createdAt).minute}',
                                      ),
                                    ],
                                  ),
                                );
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                    return Divider(endIndent: 30, indent: 30);
                                  },
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
