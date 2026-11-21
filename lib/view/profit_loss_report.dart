import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:winery_shop/view/expense_report.dart';
import 'package:winery_shop/view/purchase_order_report.dart';
import 'package:winery_shop/view/sales_order_report.dart';

import '../controllers/profit_loss.dart' as controller_pl;
import '../misc/custom_theme_data.dart';
import '../view/purchase_order.dart';
import 'components/loading_animations.dart';

class ProfitLossReport extends StatelessWidget {
  ProfitLossReport({super.key, this.isPods = false});

  final bool isPods;

  final controller_pl.ProfitLoss profitLossReportController = Get.put(
    controller_pl.ProfitLoss(),
  );

  show(BuildContext context) async {
    await showDateRangePicker(
          context: context,
          initialEntryMode: DatePickerEntryMode.calendarOnly,
          firstDate: DateTime(2025, 9, 1),
          lastDate: DateTime.now(),
          currentDate: DateTime.now(),
          saveText: 'Done',
          builder: (BuildContext context, child) {
            return Theme(
              data: ThemeData(
                primaryColor: Colors.brown,
                colorScheme: ColorScheme.dark(
                  primary: Colors.brown,
                  secondary: Colors.brown.shade300,
                ),
              ),
              child: child ?? Spacer(),
            );
          },
        )
        .then((result) {
          if (result != null) {
            profitLossReportController.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
            );
            profitLossReportController.selectedDateRange.value = result;
            profitLossReportController.createSummary(isPods: isPods);
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  Widget build(BuildContext context) {
    profitLossReportController.createSummary(isPods: isPods);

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
                            onPressed: () => show(context),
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
                                  profitLossReportController.dateSelected(true);

                                  profitLossReportController.selectedDateRange(
                                    DateTimeRange(
                                      start: DateTime(
                                        DateTime.now().year,
                                        DateTime.now().month,
                                        DateTime.now().day,
                                      ),
                                      end: DateTime.now(),
                                    ),
                                  );

                                  profitLossReportController.createSummary(
                                    isPods: isPods,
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
                                onTap: () =>
                                    profitLossReportController.createSummary(
                                      isPods: isPods,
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
                                Text('DAYS'),
                                Obx(
                                  () => Text(
                                    '${profitLossReportController.selectedDateRange.value.end.difference(profitLossReportController.selectedDateRange.value.start).inDays}',
                                    style: customThemeData(
                                      context,
                                    ).textTheme.labelLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Obx(
                        () => (profitLossReportController.loadingPurchase.value)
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
                                        // style: TextStyle(fontSize: 12),
                                      ),
                                      Text(
                                        'Rs. ${profitLossReportController.netPurchase.toStringAsFixed(2)}',
                                        style: customThemeData(
                                          context,
                                        ).textTheme.labelLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      if (!isPods)
                        Obx(
                          () =>
                              (profitLossReportController.loadingExpenses.value)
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
                                          // style: TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          'Rs. ${profitLossReportController.netExpense.toStringAsFixed(2)}',
                                          style: customThemeData(
                                            context,
                                          ).textTheme.labelLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                        ),
                      Obx(
                        () => (profitLossReportController.loadingSales.value)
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
                                        // style: TextStyle(fontSize: 12),
                                      ),
                                      Text(
                                        'Rs. ${profitLossReportController.netSales.value.toStringAsFixed(2)}',
                                        style: customThemeData(
                                          context,
                                        ).textTheme.labelLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      Obx(
                        () => (profitLossReportController.loadingSales.value)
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
                                        // style: TextStyle(fontSize: 12),
                                      ),
                                      Obx(
                                        () => Text(
                                          'Rs. ${profitLossReportController.netProfit.value.toStringAsFixed(2)}',

                                          style: customThemeData(context)
                                              .textTheme
                                              .labelLarge!
                                              .copyWith(
                                                color:
                                                    (profitLossReportController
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
                      profitLossReportController.dateSelected.value
                          ? profitLossReportController
                                        .selectedDateRange
                                        .value
                                        .start
                                        .difference(
                                          profitLossReportController
                                              .selectedDateRange
                                              .value
                                              .end,
                                        ) <
                                    Duration(days: 1)
                                ? 'Summary for ${DateFormat.yMMMMd('en_US').format(profitLossReportController.selectedDateRange.value.start)}'
                                : 'Summary for ${DateFormat.yMMMMd('en_US').format(profitLossReportController.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(profitLossReportController.selectedDateRange.value.end)}'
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
                            if (!isPods) VerticalDivider(),
                            if (!isPods)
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
                                () =>
                                    (profitLossReportController
                                        .loadingPurchase
                                        .value)
                                    ? Center(child: CircularProgressIndicator())
                                    : ListView.separated(
                                        // physics: NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.only(bottom: 20),
                                        itemCount: profitLossReportController
                                            .purchaseOrders
                                            .length,
                                        shrinkWrap: true,
                                        itemBuilder: (BuildContext context, int index) {
                                          return ListTile(
                                            onTap: () => Get.to(
                                              () => PurchaseOrder(
                                                purchaseOrder:
                                                    profitLossReportController
                                                        .purchaseOrders[index],
                                              ),
                                            ),
                                            title: Text(
                                              'Bill number : ${profitLossReportController.purchaseOrders[index].billNumber}',
                                              style: TextStyle(fontSize: 18),
                                            ),
                                            trailing: Text(
                                              profitLossReportController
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
                                                  profitLossReportController
                                                      .purchaseOrders[index]
                                                      .dealer,
                                                ),
                                                Text(
                                                  '${profitLossReportController.purchaseOrders[index].items.length} item(s)',
                                                ),
                                                Text(
                                                  'Net Total: Rs ${profitLossReportController.purchaseOrders[index].netTotal}/-',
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
                            if (!isPods)
                              Expanded(
                                child: Obx(
                                  () =>
                                      (profitLossReportController
                                          .loadingExpenses
                                          .value)
                                      ? Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : ListView.separated(
                                          // physics: NeverScrollableScrollPhysics(),
                                          itemCount: profitLossReportController
                                              .expenses
                                              .length,
                                          shrinkWrap: true,
                                          itemBuilder:
                                              (
                                                BuildContext context,
                                                int index,
                                              ) {
                                                return ListTile(
                                                  title: Text(
                                                    'Dealer : ${profitLossReportController.expenses[index].dealer}',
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
                                                        'Bill number: ${profitLossReportController.expenses[index].billNumber}\nNet Total: Rs ${profitLossReportController.expenses[index].netTotal}/-',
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
                                () =>
                                    (profitLossReportController
                                        .loadingSales
                                        .value)
                                    ? Center(child: CircularProgressIndicator())
                                    : ListView.separated(
                                        // physics: NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        itemCount: profitLossReportController
                                            .salesOrders
                                            .length,
                                        itemBuilder: (BuildContext context, int orderIndex) {
                                          return ListTile(
                                            minTileHeight: 50,
                                            title: Text(
                                              'Order number : ${profitLossReportController.salesOrders[orderIndex].id}',
                                              style: TextStyle(fontSize: 18),
                                            ),
                                            subtitle: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              spacing: 10,
                                              children: [
                                                Text(
                                                  'Gross total : Rs. ${profitLossReportController.salesOrders[orderIndex].grossTotal.toStringAsFixed(2)}\nNet total : Rs. ${profitLossReportController.salesOrders[orderIndex].netTotal.toStringAsFixed(2)}\nProfit : Rs. ${(profitLossReportController.salesOrders[orderIndex].netTotal - profitLossReportController.salesOrders[orderIndex].grossTotal).toStringAsFixed(2)}/-',
                                                ),
                                                Text(
                                                  'Remarks : ${profitLossReportController.salesOrders[orderIndex].remarks} | ${profitLossReportController.salesOrders[orderIndex].type}',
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
                                                  '${(profitLossReportController.salesOrders[orderIndex].createdAt).day}/${(profitLossReportController.salesOrders[orderIndex].createdAt).month}/${(profitLossReportController.salesOrders[orderIndex].createdAt).year}\n${(profitLossReportController.salesOrders[orderIndex].createdAt).hour}:${(profitLossReportController.salesOrders[orderIndex].createdAt).minute}',

                                                  style:
                                                      customThemeData(context)
                                                          .textTheme
                                                          .bodySmall!
                                                          .copyWith(
                                                            fontStyle: FontStyle
                                                                .italic,
                                                          ),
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
