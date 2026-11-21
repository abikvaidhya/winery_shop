import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:winery_shop/controllers/account.dart';
import 'package:winery_shop/misc/custom_theme_data.dart';

import '../controllers/cart.dart';
import '../controllers/sales_order.dart' as sales_order_controller;
import '../misc/enums.dart';
import '../misc/time_conversion.dart';
import '../models/chart_data.dart';
import '../models/sales_order.dart';
import '../view/components/loading_animations.dart';
import '../view/credit.dart';

class SalesOrderReport extends StatelessWidget {
  SalesOrderReport({
    super.key,
    this.isPods = false,
    this.isSnacks = false,
    this.isCredit = false,
  });

  final bool isPods, isSnacks, isCredit;

  final sales_order_controller.SalesOrder salesOrderController = Get.put(
    sales_order_controller.SalesOrder(),
  );

  final Cart cartController = Get.find<Cart>();

  final Account accountController = Get.find<Account>();

  @override
  Widget build(BuildContext context) {
    salesOrderController.dateSelected(false);
    salesOrderController.fetchSummary(
      isPods: isPods,
      isSnacks: isSnacks,
      isCredit: isCredit,
    );

    return Scaffold(
      appBar: (accountController.isMobile.value)
          ? AppBar(
              title: Text(
                'SALES ORDER',
                style: customThemeData(context).textTheme.labelMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.white,
                ),
              ),
            )
          : null,
      floatingActionButton: (accountController.isMobile.value)
          ? IconButton(
              onPressed: () => salesOrderController.fetchSummary(
                isPods: isPods,
                isSnacks: isSnacks,
                isCredit: isCredit,
              ),

              icon: Icon(CupertinoIcons.refresh),
            )
          : null,
      body: summaryView(context),
    );
  }

  // calendar
  show(BuildContext context) async {
    await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025, 9, 25),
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
            salesOrderController.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.difference(result.end).inDays}',
            );
            salesOrderController.selectedDateRange.value = result;
            salesOrderController.fetchSummary(
              isPods: isPods,
              isSnacks: isSnacks,
              isCredit: isCredit,
            );
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  // summary overview
  summaryView(BuildContext context) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      margin: EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Obx(
          () => Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!accountController.isMobile.value)
                    Row(
                      spacing: 10,
                      children: [
                        IconButton(
                          onPressed: Get.back,
                          icon: Icon(CupertinoIcons.back),
                        ),
                        Text(
                          isCredit
                              ? 'CREDIT SALES ORDERS'
                              : 'SALES ORDERS${isPods
                                    ? " (PODs)"
                                    : isSnacks
                                    ? " (Snacks)"
                                    : ""}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  if (!isCredit)
                    (accountController.isMobile.value)
                        ? Column(
                            children: [
                              Row(
                                spacing: 10,
                                children: [
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      // backgroundColor: Colors.brown,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 15,
                                        horizontal: 30,
                                      ),
                                    ),
                                    onPressed: () {
                                      salesOrderController.dateSelected(false);

                                      salesOrderController.selectedDateRange(
                                        DateTimeRange(
                                          start: DateTime(
                                            DateTime.now().year,
                                            DateTime.now().month,
                                            DateTime.now().day,
                                          ),
                                          end: DateTime.now(),
                                        ),
                                      );

                                      salesOrderController.fetchSummary(
                                        isPods: isPods,
                                        isSnacks: isSnacks,
                                        isCredit: isCredit,
                                        showAll: false,
                                      );
                                    },
                                    child: Text(
                                      'Show for today',
                                      style: customThemeData(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(color: Colors.brown),
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.brown,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 15,
                                        horizontal: 30,
                                      ),
                                    ),
                                    onPressed: () => salesOrderController.fetchSummary(
                                      isPods: isPods,
                                      isSnacks: isSnacks,
                                      isCredit: isCredit,
                                      showAll: true,
                                    ),
                                    child: Text(
                                      'Show All',
                                      style: customThemeData(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            color: CupertinoColors.white,
                                          ),
                                    ),
                                  ),

                                  IconButton(
                                    icon: Icon(CupertinoIcons.calendar),
                                    onPressed: () => show(context),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Row(
                            spacing: 10,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 15,
                                    horizontal: 30,
                                  ),
                                ),
                                onPressed: () {
                                  salesOrderController.dateSelected(false);

                                  salesOrderController.selectedDateRange(
                                    DateTimeRange(
                                      start: DateTime(
                                        DateTime.now().year,
                                        DateTime.now().month,
                                        DateTime.now().day,
                                      ),
                                      end: DateTime.now(),
                                    ),
                                  );

                                  salesOrderController.fetchSummary(
                                    isPods: isPods,
                                    isSnacks: isSnacks,
                                    isCredit: isCredit,
                                    showAll: false,
                                  );
                                },
                                child: Text(
                                  'Show for today',
                                  style: customThemeData(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(color: Colors.brown),
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.brown,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 15,
                                    horizontal: 30,
                                  ),
                                ),
                                onPressed: () => salesOrderController.fetchSummary(
                                  isPods: isPods,
                                  isSnacks: isSnacks,
                                  isCredit: isCredit,
                                  showAll: true,
                                ),
                                child: Text(
                                  'Show All',
                                  style: customThemeData(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(color: CupertinoColors.white),
                                ),
                              ),

                              IconButton(
                                icon: Icon(CupertinoIcons.calendar),
                                onPressed: () => show(context),
                              ),
                              IconButton(
                                onPressed: () {
                                  salesOrderController.fetchSummary(
                                    isPods: isPods,
                                    isSnacks: isSnacks,
                                    isCredit: isCredit,
                                  );
                                },

                                icon: Icon(CupertinoIcons.refresh),
                              ),
                            ],
                          ),
                ],
              ),

              // day wise seeker
              if (salesOrderController.selectedDateRange.value.end
                      .difference(salesOrderController.selectedDateRange.value.start)
                      .inDays <=
                  1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 20,
                  children: [
                    // previous date
                    IconButton(
                      icon: Icon(CupertinoIcons.back),
                      onPressed: () {
                        salesOrderController.dateSelected(true);
                        salesOrderController.selectedDateRange(
                          DateTimeRange(
                            start: salesOrderController.selectedDateRange.value.start
                                .subtract(Duration(days: 1)),
                            end: salesOrderController.selectedDateRange.value.start
                                .subtract(Duration(days: 1)),
                          ),
                        );
                        salesOrderController.fetchSummary(
                          isPods: isPods,
                          isSnacks: isSnacks,
                          isCredit: isCredit,
                          showAll: false,
                        );
                      },
                    ),

                    // selected date
                    Text(
                      utcToNepaliString(
                        salesOrderController.selectedDateRange.value.start.toString(),
                      ).split(' ')[0],
                      style: customThemeData(context).textTheme.labelSmall,
                    ),

                    // next date
                    IconButton(
                      icon: Icon(
                        CupertinoIcons.forward,
                        color:
                            salesOrderController.selectedDateRange.value.end.isBefore(
                              DateTime(
                                DateTime.now().year,
                                DateTime.now().month,
                                DateTime.now().day,
                              ),
                            )
                            ? null
                            : Colors.grey,
                      ),
                      onPressed: () {
                        if (salesOrderController.selectedDateRange.value.end.isBefore(
                          DateTime(
                            DateTime.now().year,
                            DateTime.now().month,
                            DateTime.now().day,
                          ),
                        )) {
                          salesOrderController.dateSelected(true);
                          salesOrderController.selectedDateRange(
                            DateTimeRange(
                              start: salesOrderController.selectedDateRange.value.start
                                  .add(Duration(days: 1)),
                              end: salesOrderController.selectedDateRange.value.start.add(
                                Duration(days: 1),
                              ),
                            ),
                          );
                          salesOrderController.fetchSummary(
                            isPods: isPods,
                            isSnacks: isSnacks,
                            isCredit: isCredit,
                            showAll: false,
                          );
                        }
                      },
                    ),
                  ],
                ),

              // sales order summary
              Wrap(
                alignment: WrapAlignment.center,
                runSpacing: 20,
                spacing: 20,
                children: [
                  if (!isCredit &&
                      salesOrderController.selectedDateRange.value.end
                              .difference(
                                salesOrderController.selectedDateRange.value.start,
                              )
                              .inDays >=
                          1)
                    (salesOrderController.loading.value)
                        ? ReportHeaderTileShimmer()
                        : Card(
                            margin: EdgeInsets.zero,
                            color: Colors.brown.shade100,
                            child: SizedBox(
                              height: 100,
                              width: 200,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 10,
                                children: [
                                  Text('DAY(S)'),
                                  Text(
                                    "${salesOrderController.selectedDateRange.value.end.difference(salesOrderController.selectedDateRange.value.start).inDays}",
                                    style: customThemeData(
                                      context,
                                    ).textTheme.labelLarge,
                                  ),
                                ],
                              ),
                            ),
                          ),
                  (salesOrderController.loading.value)
                      ? ReportHeaderTileShimmer()
                      : Card(
                          margin: EdgeInsets.zero,
                          color: Colors.brown.shade100,
                          child: SizedBox(
                            height: 100,
                            width: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10,
                              children: [
                                Text(
                                  (isCredit) ? 'GROSS CREDIT' : 'GROSS SALES',
                                ),
                                Text(
                                  'Rs. ${salesOrderController.grossSales.toStringAsFixed(2)}',
                                  style: customThemeData(
                                    context,
                                  ).textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrderController.loading.value)
                      ? ReportHeaderTileShimmer()
                      : Card(
                          margin: EdgeInsets.zero,
                          color: Colors.brown.shade100,
                          child: SizedBox(
                            height: 100,
                            width: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10,
                              children: [
                                Text((isCredit) ? 'NET CREDIT' : 'NET SALES'),
                                Text(
                                  'Rs. ${salesOrderController.netSales.toStringAsFixed(2)}',
                                  style: customThemeData(
                                    context,
                                  ).textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrderController.loading.value)
                      ? ReportHeaderTileShimmer()
                      : Card(
                          margin: EdgeInsets.zero,
                          color: Colors.brown.shade100,
                          child: SizedBox(
                            height: 100,
                            width: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10,
                              children: [
                                Text('PROFIT'),
                                Text(
                                  'Rs. ${salesOrderController.netProfit.toStringAsFixed(2)}',
                                  style: customThemeData(
                                    context,
                                  ).textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrderController.loading.value)
                      ? ReportHeaderTileShimmer()
                      : Card(
                          margin: EdgeInsets.zero,
                          color: Colors.brown.shade100,
                          child: SizedBox(
                            height: 100,
                            width: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10,
                              children: [
                                Text('ITEMS SOLD'),
                                Text(
                                  '${salesOrderController.totalItems.toString()} (${salesOrderController.totalQuantity.toString()})',
                                  style: customThemeData(
                                    context,
                                  ).textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrderController.loading.value)
                      ? ReportHeaderTileShimmer()
                      : Card(
                          margin: EdgeInsets.zero,
                          color: Colors.brown.shade100,
                          child: SizedBox(
                            height: 100,
                            width: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 10,
                              children: [
                                Text(
                                  (isCredit) ? 'TOTAL CREDIT' : 'TOTAL SALES',
                                ),
                                Text(
                                  salesOrderController.filteredSalesOrders.length
                                      .toString(),
                                  style: customThemeData(
                                    context,
                                  ).textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),

              if (!accountController.isMobile.value)
                Expanded(
                  child: PageView(
                    children: [
                      Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(endIndent: 10, indent: 10),
                          (!isCredit)
                              ? Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // remarks chips
                                    (salesOrderController.loading.value)
                                        ? ReportChipsShimmer()
                                        : Wrap(
                                            spacing: 10,
                                            runSpacing: 5,
                                            children: [
                                              for (var r
                                                  in salesOrderController.paymentTypeList)
                                                Obx(
                                                  () => ChoiceChip(
                                                    label: Text(
                                                      r,
                                                      style: customThemeData(
                                                        context,
                                                      ).textTheme.bodySmall,
                                                    ),
                                                    selected:
                                                        salesOrderController
                                                            .selectedPayment
                                                            .value ==
                                                        getRemark(r),
                                                    onSelected: (v) {
                                                      if (salesOrderController
                                                              .selectedPayment
                                                              .value ==
                                                          null) {
                                                        salesOrderController
                                                                .selectedPayment =
                                                            (getRemark(r)).obs;
                                                      } else if (salesOrderController
                                                              .selectedPayment
                                                              .value !=
                                                          getRemark(r)) {
                                                        salesOrderController
                                                            .selectedPayment
                                                            .value = getRemark(
                                                          r,
                                                        );
                                                      } else {
                                                        salesOrderController
                                                                .selectedPayment =
                                                            null.obs;
                                                      }

                                                      salesOrderController
                                                          .filterSalesOrders(
                                                            remove: !v,
                                                          );

                                                      debugPrint(
                                                        '>> filtered list count: ${salesOrderController.filteredSalesOrders.length}',
                                                      );
                                                    },
                                                  ),
                                                ),
                                            ],
                                          ),

                                    // location chips
                                    Obx(
                                      () => Wrap(
                                        spacing: 10,
                                        runSpacing: 5,
                                        children: [
                                          (salesOrderController.loading.value)
                                              ? ReportChipsShimmer()
                                              : ChoiceChip(
                                                  label: Text(
                                                    Type.store.name,
                                                    style: customThemeData(
                                                      context,
                                                    ).textTheme.bodyMedium,
                                                  ),
                                                  selected:
                                                      salesOrderController
                                                          .selectedType
                                                          .value ==
                                                      Type.store,
                                                  onSelected: (v) {
                                                    if (salesOrderController
                                                            .selectedType
                                                            .value ==
                                                        null) {
                                                      salesOrderController.selectedType =
                                                          Type.store.obs;
                                                    } else if (salesOrderController
                                                            .selectedType
                                                            .value !=
                                                        Type.store) {
                                                      salesOrderController
                                                              .selectedType
                                                              .value =
                                                          Type.store;
                                                    } else {
                                                      salesOrderController.selectedType =
                                                          null.obs;
                                                    }

                                                    salesOrderController
                                                        .filterSalesOrders();
                                                  },
                                                ),

                                          (salesOrderController.loading.value)
                                              ? ReportChipsShimmer()
                                              : ChoiceChip(
                                                  label: Text(
                                                    Type.lc.name,
                                                    style: customThemeData(
                                                      context,
                                                    ).textTheme.bodyMedium,
                                                  ),
                                                  selected:
                                                      salesOrderController
                                                          .selectedType
                                                          .value ==
                                                      Type.lc,
                                                  onSelected: (v) {
                                                    if (salesOrderController
                                                            .selectedType
                                                            .value ==
                                                        null) {
                                                      salesOrderController.selectedType =
                                                          Type.lc.obs;
                                                    } else if (salesOrderController
                                                            .selectedType
                                                            .value !=
                                                        Type.lc) {
                                                      salesOrderController
                                                              .selectedType
                                                              .value =
                                                          Type.lc;
                                                    } else {
                                                      salesOrderController.selectedType =
                                                          null.obs;
                                                    }
                                                    salesOrderController
                                                        .filterSalesOrders();
                                                  },
                                                ),
                                          (salesOrderController.loading.value)
                                              ? ReportChipsShimmer()
                                              : ChoiceChip(
                                                  label: Text(
                                                    Type.delivery.name,
                                                    style: customThemeData(
                                                      context,
                                                    ).textTheme.bodyMedium,
                                                  ),
                                                  selected:
                                                      salesOrderController
                                                          .selectedType
                                                          .value ==
                                                      Type.delivery,
                                                  onSelected: (v) {
                                                    if (salesOrderController
                                                            .selectedType
                                                            .value ==
                                                        null) {
                                                      salesOrderController.selectedType =
                                                          Type.delivery.obs;
                                                    } else if (salesOrderController
                                                            .selectedType
                                                            .value !=
                                                        Type.delivery) {
                                                      salesOrderController
                                                              .selectedType
                                                              .value =
                                                          Type.delivery;
                                                    } else {
                                                      salesOrderController.selectedType =
                                                          null.obs;
                                                    }
                                                    salesOrderController
                                                        .filterSalesOrders();
                                                  },
                                                ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              // credit type chips
                              : Obx(
                                  () => Wrap(
                                    spacing: 10,
                                    children: [
                                      (salesOrderController.loading.value)
                                          ? ReportChipsShimmer()
                                          : ChoiceChip(
                                              label: Text(
                                                'Cleared',
                                                style: customThemeData(
                                                  context,
                                                ).textTheme.bodyMedium,
                                              ),
                                              selected:
                                                  salesOrderController
                                                          .selectedCredit
                                                          .value !=
                                                      null &&
                                                  salesOrderController
                                                          .selectedCredit
                                                          .value ==
                                                      Credits.paid,
                                              onSelected: (v) {
                                                if (v) {
                                                  salesOrderController.selectedCredit =
                                                      Credits.paid.obs;
                                                } else {
                                                  salesOrderController.selectedCredit =
                                                      null.obs;
                                                }

                                                salesOrderController.filterSalesOrders(
                                                  remove: !v,
                                                  isCredit: true,
                                                );
                                              },
                                            ),
                                      (salesOrderController.loading.value)
                                          ? ReportChipsShimmer()
                                          : ChoiceChip(
                                              label: Text(
                                                'Pending',
                                                style: customThemeData(
                                                  context,
                                                ).textTheme.bodyMedium,
                                              ),
                                              selected:
                                                  salesOrderController
                                                          .selectedCredit
                                                          .value !=
                                                      null &&
                                                  salesOrderController
                                                          .selectedCredit
                                                          .value ==
                                                      Credits.pending,
                                              onSelected: (v) {
                                                if (v) {
                                                  salesOrderController.selectedCredit =
                                                      Credits.pending.obs;
                                                } else {
                                                  salesOrderController.selectedCredit =
                                                      null.obs;
                                                }
                                                salesOrderController.filterSalesOrders(
                                                  remove: !v,
                                                  isCredit: true,
                                                );
                                              },
                                            ),
                                    ],
                                  ),
                                ),

                          // report title
                          Text(
                            (isCredit) ? 'Credit Sales Orders' : 'Sales Orders',
                            style: TextStyle(fontSize: 18),
                          ),

                          // sales order list
                          Expanded(
                            child: Obx(
                              () => (salesOrderController.loading.value)
                                  ? ListView.separated(
                                      physics: NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: 7,
                                      itemBuilder:
                                          (
                                            BuildContext context,
                                            int orderIndex,
                                          ) => ListTileShimmer(),
                                      separatorBuilder:
                                          (BuildContext context, int index) {
                                            return Divider(
                                              endIndent: 30,
                                              indent: 30,
                                            );
                                          },
                                    )
                                  : SingleChildScrollView(
                                      physics: AlwaysScrollableScrollPhysics(),
                                      child: ListView.separated(
                                        physics: NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        itemCount: salesOrderController
                                            .filteredSalesOrders
                                            .length,
                                        itemBuilder: (BuildContext context, int orderIndex) {
                                          SalesOrder
                                          salesOrderRecord = salesOrderController
                                              .filteredSalesOrders[orderIndex];
                                          return ListTile(
                                            minTileHeight: 40,
                                            onTap: () {
                                              if (isCredit) {
                                                salesOrderController.payment(
                                                  getRemark(
                                                    salesOrderRecord.remarks,
                                                  ),
                                                );
                                                if (salesOrderController.payment.value ==
                                                    Remarks.others) {
                                                  salesOrderController
                                                          .remarksController
                                                          .value
                                                          .text =
                                                      salesOrderRecord.remarks;
                                                }
                                                Get.to(
                                                  () => Credit(
                                                    creditOrder:
                                                        salesOrderRecord,
                                                  ),
                                                )!.whenComplete(() {
                                                  salesOrderController.fetchSummary(
                                                    isPods: isPods,
                                                    isSnacks: isSnacks,
                                                    isCredit: isCredit,
                                                  );
                                                });
                                              }
                                            },
                                            leading: (isCredit)
                                                ? Icon(
                                                    (salesOrderRecord.paid)
                                                        ? Icons.done
                                                        : Icons.error_outline,
                                                  )
                                                : null,
                                            title: Text(
                                              isCredit
                                                  ? 'Order number : ${salesOrderRecord.id} || ${salesOrderRecord.customerDetail}'
                                                  : 'Order number : ${salesOrderRecord.id}',
                                            ),
                                            subtitle: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              spacing: 10,
                                              children: [
                                                Text(
                                                  'Gross total : Rs. ${salesOrderRecord.grossTotal.toStringAsFixed(2)}\nNet total : Rs. ${salesOrderRecord.netTotal.toStringAsFixed(2)}\nProfit : Rs. ${(salesOrderRecord.netTotal - salesOrderRecord.grossTotal).toStringAsFixed(2)}/-',
                                                ),

                                                ListView.builder(
                                                  itemCount: salesOrderController
                                                      .filteredSalesOrders[orderIndex]
                                                      .products
                                                      .keys
                                                      .length,
                                                  shrinkWrap: true,
                                                  physics:
                                                      NeverScrollableScrollPhysics(),
                                                  itemBuilder:
                                                      (
                                                        BuildContext context,
                                                        int productIndex,
                                                      ) {
                                                        return Text(
                                                          '${productIndex + 1}. ${salesOrderRecord.products.keys.toList()[productIndex]} x ${salesOrderRecord.products[salesOrderRecord.products.keys.toList()[productIndex]]}',
                                                        );
                                                      },
                                                ),
                                                if (!isCredit)
                                                  Text(
                                                    'Remarks : ${salesOrderRecord.remarks}',
                                                  ),
                                              ],
                                            ),
                                            trailing: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Text(
                                                  textAlign: TextAlign.center,
                                                  full24To12(
                                                    salesOrderRecord.createdAt
                                                        .toString(),
                                                  ).replaceFirst(' ', '   '),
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
                          ),
                        ],
                      ),
                      if (!accountController.isMobile.value) graphView(context),
                    ],
                  ),
                ),

              // SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // graph overview
  graphView(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SfCircularChart(
            tooltipBehavior: TooltipBehavior(enable: true),
            annotations: <CircularChartAnnotation>[
              CircularChartAnnotation(
                widget: PhysicalModel(
                  shape: BoxShape.circle,
                  elevation: 5,
                  shadowColor: Colors.black,
                  color: const Color.fromRGBO(230, 230, 230, 1),
                  child: SizedBox(),
                ),
              ),
            ],
            series: <CircularSeries<ChartData, String>>[
              PieSeries<ChartData, String>(
                dataSource: salesOrderController.salesOrderItemChartData,
                dataLabelSettings: DataLabelSettings(
                  isVisible: true,
                  useSeriesColor: true,
                  labelIntersectAction: LabelIntersectAction.shift,
                  labelPosition: ChartDataLabelPosition.outside,
                  connectorLineSettings: ConnectorLineSettings(
                    type: ConnectorType.curve,
                    length: '25%',
                  ),
                ),
                sortingOrder: SortingOrder.ascending,
                sortFieldValueMapper: (ChartData data, _) => data.name,
                xValueMapper: (ChartData data, _) => data.name,
                yValueMapper: (ChartData data, _) => data.qty,
                dataLabelMapper: (ChartData data, _) => data.name,
                animationDuration: 200,
                radius: '70%',
              ),
            ],
            title: ChartTitle(
              text: 'ITEMS SUMMARY',
              textStyle: customThemeData(
                context,
              ).textTheme.labelMedium!.copyWith(fontWeight: FontWeight.w500),
            ),
            legend: Legend(
              isVisible: true,
              isResponsive: true,
              legendItemBuilder:
                  (String name, dynamic series, dynamic point, int index) {
                    return SizedBox(
                      width: 480,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            spacing: 10,
                            children: [
                              Text('${index + 1}.'),
                              Text(
                                point.x.toString(),
                                style: customThemeData(context)
                                    .textTheme
                                    .bodyMedium!
                                    .copyWith(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          Row(
                            spacing: 5,
                            children: [
                              Text(
                                '${salesOrderController.salesOrderItemChartData[salesOrderController.salesOrderItemChartData.indexWhere((e) => e.name == name)].rate} x',
                              ),
                              Text(point.y.toString()),
                              Text(
                                ': ${salesOrderController.salesOrderItemChartData[salesOrderController.salesOrderItemChartData.indexWhere((e) => e.name == name)].price}/-',
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
            ),
          ),
        ),
      ],
    );
  }
}
