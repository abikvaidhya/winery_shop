import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:universal_platform/universal_platform.dart';
import '../controllers/profit_loss.dart' as controller_pl;
import '../screens/purchase_order.dart';

class ProfitLossReport extends StatefulWidget {
  const ProfitLossReport({super.key, this.isPods = false});

  final bool isPods;

  @override
  State<ProfitLossReport> createState() => _ProfitLossReportState();
}

class _ProfitLossReportState extends State<ProfitLossReport> {
  controller_pl.ProfitLoss profitLossReport = Get.put(
    controller_pl.ProfitLoss(),
  );

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    profitLossReport.createSummary(isPods: widget.isPods);
  }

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
            profitLossReport.selectedDateRange.value = result;
            profitLossReport.createSummary(isPods: widget.isPods);
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    Get.delete<controller_pl.ProfitLoss>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profit/Loss Statement${(widget.isPods) ? " (PODs)" : ""}'),
        centerTitle: true,
        actions: [
          MenuAnchor(
            builder:
                (
                  BuildContext context,
                  MenuController controller,
                  Widget? child,
                ) {
                  return IconButton(
                    onPressed: () {
                      if (controller.isOpen) {
                        controller.close();
                      } else {
                        controller.open();
                      }
                    },
                    icon: const Icon(Icons.more_horiz),
                    tooltip: 'Show menu',
                  );
                },
            menuChildren: [
              ListTile(
                title: Text(' Show All '),
                onTap: () => profitLossReport.createSummary(
                  isPods: widget.isPods,
                  showAll: true,
                ),
              ),

              ListTile(onTap: show, title: Text(' Pick date ')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          spacing: 20,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header
            Column(
              children: [
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      profitLossReport.dateSelected.value
                          ? Expanded(
                              child: Text(
                                (profitLossReport.selectedDateRange.value.start
                                        .isAtSameMomentAs(
                                          profitLossReport
                                              .selectedDateRange
                                              .value
                                              .end,
                                        ))
                                    ? 'Summary for ${DateFormat.yMMMMd('en_US').format(profitLossReport.selectedDateRange.value.start)}'
                                    : 'Summary for ${DateFormat.yMMMMd('en_US').format(profitLossReport.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(profitLossReport.selectedDateRange.value.end)}',
                                style: TextStyle(fontSize: 18),
                              ),
                            )
                          : Text(
                              'Summary for ${DateTime.now().month}/${DateTime.now().year}',
                              style: TextStyle(fontSize: 18),
                            ),
                    ],
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    if (UniversalPlatform.isWeb ||
                        UniversalPlatform.isDesktopOrWeb)
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        margin: EdgeInsets.all(10),
                        height: 130,
                        width: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.brown),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Text('Day(s)'),
                            Obx(
                              () => Text(
                                (profitLossReport.dateSelected.value)
                                    ? '${profitLossReport.selectedDateRange.value.duration.inDays + 1}'
                                    : '1',
                              ),
                            ),
                          ],
                        ),
                      ),
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      margin: EdgeInsets.all(10),
                      height: 130,
                      width: 200,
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
                    if (!widget.isPods)
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        margin: EdgeInsets.all(10),
                        height: 130,
                        width: 200,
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
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      margin: EdgeInsets.all(10),
                      height: 130,
                      width: 200,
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
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      margin: EdgeInsets.all(10),
                      height: 130,
                      width: 200,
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
                                            .isLowerThan(500))
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                ),
                                Icon(
                                  (profitLossReport.netProfit.value.isLowerThan(
                                        500,
                                      ))
                                      ? Icons.arrow_drop_down_outlined
                                      : Icons.arrow_drop_up_outlined,
                                  color:
                                      (profitLossReport.netProfit.value
                                          .isLowerThan(500))
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            if (UniversalPlatform.isWeb || UniversalPlatform.isDesktopOrWeb)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Divider(indent: 20, endIndent: 20),

                    // section title
                    SizedBox(
                      height: 40,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Purchase Orders',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                          if (!widget.isPods) VerticalDivider(),
                          if (!widget.isPods)
                            Expanded(
                              child: Text(
                                'Expenses',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                          VerticalDivider(),
                          Expanded(
                            child: Text(
                              'Sales Order',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Divider(indent: 50, endIndent: 50),

                    // reports
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // purchase orders
                          Expanded(
                            child: Obx(
                              () => (profitLossReport.loadingPurchase.value)
                                  ? Center(child: CircularProgressIndicator())
                                  : ListView.separated(
                                      // physics: NeverScrollableScrollPhysics(),
                                      padding: EdgeInsets.only(bottom: 20),
                                      itemCount: profitLossReport
                                          .purchaseOrders
                                          .length,
                                      shrinkWrap: true,
                                      itemBuilder: (BuildContext context, int index) {
                                        return ListTile(
                                          onTap: () => Get.to(
                                            () => PurchaseOrder(
                                              purchaseOrder: profitLossReport
                                                  .purchaseOrders[index],
                                            ),
                                          ),
                                          title: Text(
                                            'Bill number : ${profitLossReport.purchaseOrders[index].billNumber}',
                                            style: TextStyle(fontSize: 18),
                                          ),
                                          trailing: Text(
                                            profitLossReport
                                                .purchaseOrders[index]
                                                .createdAt
                                                .toString()
                                                .split(' ')[0],
                                          ),
                                          subtitle: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            spacing: 10,
                                            children: [
                                              Text(
                                                profitLossReport
                                                    .purchaseOrders[index]
                                                    .dealer,
                                              ),
                                              Text(
                                                '${profitLossReport.purchaseOrders[index].items.length} item(s)',
                                              ),
                                              Text(
                                                'Net Total: Rs ${profitLossReport.purchaseOrders[index].netTotal}/-',
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      separatorBuilder:
                                          (BuildContext context, int index) {
                                            return Divider(
                                              indent: 20,
                                              endIndent: 30,
                                            );
                                          },
                                    ),
                            ),
                          ),

                          // expenses
                          if (!widget.isPods)
                            Expanded(
                              child: Obx(
                                () => (profitLossReport.loadingExpenses.value)
                                    ? Center(child: CircularProgressIndicator())
                                    : ListView.separated(
                                        // physics: NeverScrollableScrollPhysics(),
                                        itemCount:
                                            profitLossReport.expenses.length,
                                        shrinkWrap: true,
                                        itemBuilder: (BuildContext context, int index) {
                                          return ListTile(
                                            title: Text(
                                              'Dealer : ${profitLossReport.expenses[index].dealer}',
                                              style: TextStyle(fontSize: 18),
                                            ),
                                            subtitle: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Bill number: ${profitLossReport.expenses[index].billNumber}\nNet Total: Rs ${profitLossReport.expenses[index].netTotal}/-',
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        separatorBuilder:
                                            (BuildContext context, int index) {
                                              return Divider(
                                                indent: 20,
                                                endIndent: 30,
                                              );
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
                                      // physics: NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount:
                                          profitLossReport.salesOrders.length,
                                      itemBuilder: (BuildContext context, int orderIndex) {
                                        return ListTile(
                                          minTileHeight: 50,
                                          title: Text(
                                            'Order number : ${profitLossReport.salesOrders[orderIndex].id}',
                                            style: TextStyle(fontSize: 18),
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
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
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
                                            return Divider(
                                              endIndent: 30,
                                              indent: 30,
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
          ],
        ),
      ),
    );
  }
}
