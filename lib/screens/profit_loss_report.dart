import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:winery_shop/screens/expense_report.dart';
import 'package:winery_shop/screens/purchase_order_report.dart';
import 'package:winery_shop/screens/sales_order_report.dart';
import '../controllers/profit_loss.dart' as controller_pl;
import '../screens/purchase_order.dart';
import 'components/loading_animations.dart';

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
    return ResponsiveBuilder(
      builder: (BuildContext context, SizingInformation screen) => Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        margin: EdgeInsets.all(10),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header
              Column(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ANALYTICS',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Row(
                        spacing: 10,
                        children: [
                          IconButton(
                            icon: Icon(CupertinoIcons.calendar),
                            onPressed: show,
                          ),
                          // option menu pop-up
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
                                    tooltip: 'Show more options',
                                  );
                                },
                            menuChildren: [
                              ListTile(
                                title: Text(' Show for today '),
                                onTap: () {
                                  profitLossReport.dateSelected(true);

                                  profitLossReport.selectedDateRange(
                                    DateTimeRange(
                                      start: DateTime(
                                        DateTime.now().year,
                                        DateTime.now().month,
                                        DateTime.now().day,
                                      ),
                                      end: DateTime.now(),
                                    ),
                                  );

                                  profitLossReport.createSummary(
                                    isPods: widget.isPods,
                                    showAll: false,
                                  );
                                },
                              ),
                              // ListTile(
                              //   title: Text(' Show for this week '),
                              //   onTap: () {
                              //     profitLossReport.dateSelected(true);
                              //
                              //     profitLossReport.selectedDateRange(
                              //       DateTimeRange(
                              //         start: DateTime(
                              //           DateTime.now().year,
                              //           DateTime.now().month,
                              //           DateTime.now().weekday,
                              //         ),
                              //         end: DateTime.now(),
                              //       ),
                              //     );
                              //
                              //     profitLossReport.createSummary(
                              //       isPods: widget.isPods,
                              //       showAll: false,
                              //     );
                              //   },
                              // ),
                              ListTile(
                                title: Text(' Show All '),
                                onTap: () => profitLossReport.createSummary(
                                  isPods: widget.isPods,
                                  showAll: true,
                                ),
                              ),
                              // ListTile(onTap: show, title: Text(' Pick date ')),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      if (screen.isDesktop || screen.isLarge || screen.isTablet)
                        Card(
                          margin: EdgeInsets.zero,
                          color: Colors.brown.shade100,
                          child: SizedBox(
                            height: 100,
                            width: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 5,
                              children: [
                                Text('DAYS', style: TextStyle(fontSize: 12)),
                                Obx(
                                  () => Text(
                                    '${profitLossReport.selectedDateRange.value.end.difference(profitLossReport.selectedDateRange.value.start).inDays}',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Obx(
                        () => (profitLossReport.loadingPurchase.value)
                            ? TileShimmer()
                            : Card(
                                margin: EdgeInsets.zero,
                                color: Colors.brown.shade100,
                                child: SizedBox(
                                  height: 100,
                                  width: 200,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    spacing: 5,
                                    children: [
                                      Text(
                                        'NET PURCHASE',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      Text(
                                        'Rs. ${profitLossReport.netPurchase.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      if (!widget.isPods)
                        Obx(
                          () => (profitLossReport.loadingExpenses.value)
                              ? TileShimmer()
                              : Card(
                                  margin: EdgeInsets.zero,
                                  color: Colors.brown.shade100,
                                  child: SizedBox(
                                    height: 100,
                                    width: 200,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      spacing: 5,
                                      children: [
                                        Text(
                                          'NET EXPENSES',
                                          style: TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          'Rs. ${profitLossReport.netExpense.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      Obx(
                        () => (profitLossReport.loadingSales.value)
                            ? TileShimmer()
                            : Card(
                                margin: EdgeInsets.zero,
                                color: Colors.brown.shade100,
                                child: SizedBox(
                                  height: 100,
                                  width: 200,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    spacing: 5,
                                    children: [
                                      Text(
                                        'NET SALES',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      Text(
                                        'Rs. ${profitLossReport.netSales.value.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      Obx(
                        () => (profitLossReport.loadingSales.value)
                            ? TileShimmer()
                            : Card(
                                margin: EdgeInsets.zero,
                                color: Colors.brown.shade100,
                                child: SizedBox(
                                  height: 100,
                                  width: 200,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    spacing: 5,
                                    children: [
                                      Text(
                                        'NET PROFIT',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      Obx(
                                        () => Text(
                                          'Rs. ${profitLossReport.netProfit.value.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w500,
                                            color:
                                                (profitLossReport
                                                    .netProfit
                                                    .value
                                                    .isLowerThan(500))
                                                ? Colors.red
                                                : Colors.green,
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
                ],
              ),

              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      profitLossReport.dateSelected.value
                          ? profitLossReport.selectedDateRange.value.start
                                        .difference(
                                          profitLossReport
                                              .selectedDateRange
                                              .value
                                              .end,
                                        ) <
                                    Duration(days: 1)
                                ? 'Summary for ${DateFormat.yMMMMd('en_US').format(profitLossReport.selectedDateRange.value.start)}'
                                : 'Summary for ${DateFormat.yMMMMd('en_US').format(profitLossReport.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(profitLossReport.selectedDateRange.value.end)}'
                          : 'Summary for this month',
                      style: TextStyle(
                        // fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),

              if (screen.isDesktop || screen.isLarge || screen.isTablet)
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
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'PURCHASE ORDERS',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(CupertinoIcons.ellipsis),
                                    onPressed: () =>
                                        Get.to(() => PurchaseOrderReport()),
                                  ),
                                ],
                              ),
                            ),
                            if (!widget.isPods) VerticalDivider(),
                            if (!widget.isPods)
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'EXPENSES',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(CupertinoIcons.ellipsis),
                                      onPressed: () =>
                                          Get.to(() => ExpensesReport()),
                                    ),
                                  ],
                                ),
                              ),
                            VerticalDivider(),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'SALES ORDERS',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(CupertinoIcons.ellipsis),
                                    onPressed: () =>
                                        Get.to(() => SalesOrderReport()),
                                  ),
                                ],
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
                                      ? Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : ListView.separated(
                                          // physics: NeverScrollableScrollPhysics(),
                                          itemCount:
                                              profitLossReport.expenses.length,
                                          shrinkWrap: true,
                                          itemBuilder:
                                              (
                                                BuildContext context,
                                                int index,
                                              ) {
                                                return ListTile(
                                                  title: Text(
                                                    'Dealer : ${profitLossReport.expenses[index].dealer}',
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                    ),
                                                  ),
                                                  subtitle: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Bill number: ${profitLossReport.expenses[index].billNumber}\nNet Total: Rs ${profitLossReport.expenses[index].netTotal}/-',
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                          separatorBuilder:
                                              (
                                                BuildContext context,
                                                int index,
                                              ) {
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
      ),
    );
  }
}
