import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:winery_shop/controllers/account.dart';
import 'package:winery_shop/misc/custom_theme_data.dart';
import '../controllers/cart.dart';
import '../misc/enums.dart';
import '../view/components/loading_animations.dart';
import '../view/credit.dart';
import '../models/chart_data.dart';
import '../models/sales_order.dart';
import '../controllers/sales_order.dart' as sales_order_controller;
import '../misc/time_conversion.dart';

class SalesOrderReport extends StatefulWidget {
  const SalesOrderReport({
    super.key,
    this.isPods = false,
    this.isSnacks = false,
    this.isCredit = false,
  });

  final bool isPods, isSnacks, isCredit;

  @override
  State<SalesOrderReport> createState() => _SalesOrderReportState();
}

class _SalesOrderReportState extends State<SalesOrderReport> {
  sales_order_controller.SalesOrder salesOrder = Get.put(
    sales_order_controller.SalesOrder(),
  );
  Cart cart = Get.find<Cart>();
  Account account = Get.find<Account>();

  // Inventory inventory = Get.find<Inventory>();

  @override
  initState() {
    super.initState();
    salesOrder.dateSelected(false);
    salesOrder.fetchSummary(
      isPods: widget.isPods,
      isSnacks: widget.isSnacks,
      isCredit: widget.isCredit,
    );
  }

  // calendar
  show() async {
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
            salesOrder.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.difference(result.end).inDays}',
            );
            salesOrder.selectedDateRange.value = result;
            salesOrder.fetchSummary(
              isPods: widget.isPods,
              isSnacks: widget.isSnacks,
              isCredit: widget.isCredit,
            );
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  void dispose() {
    super.dispose();
    Get.delete<sales_order_controller.SalesOrder>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (account.isMobile.value)
          ? AppBar(
              title: Text(
                'SALES ORDER',
                style: CustomThemeData.appThemeData.textTheme.labelMedium!
                    .copyWith(
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
              ),
            )
          : null,
      floatingActionButton: (account.isMobile.value)
          ? IconButton(
              onPressed: () => salesOrder.fetchSummary(
                isPods: widget.isPods,
                isSnacks: widget.isSnacks,
                isCredit: widget.isCredit,
              ),

              icon: Icon(CupertinoIcons.refresh),
            )
          : null,
      body: summaryView(),
    );
  }

  // summary overview
  summaryView() {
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
                  if (!account.isMobile.value)
                    Row(
                      spacing: 10,
                      children: [
                        IconButton(
                          onPressed: Get.back,
                          icon: Icon(CupertinoIcons.back),
                        ),
                        Text(
                          widget.isCredit
                              ? 'CREDIT SALES ORDERS'
                              : 'SALES ORDERS${widget.isPods
                                    ? " (PODs)"
                                    : widget.isSnacks
                                    ? " (Snacks)"
                                    : ""}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  if (!widget.isCredit)
                    (account.isMobile.value)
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
                                      salesOrder.dateSelected(false);

                                      salesOrder.selectedDateRange(
                                        DateTimeRange(
                                          start: DateTime(
                                            DateTime.now().year,
                                            DateTime.now().month,
                                            DateTime.now().day,
                                          ),
                                          end: DateTime.now(),
                                        ),
                                      );

                                      salesOrder.fetchSummary(
                                        isPods: widget.isPods,
                                        isSnacks: widget.isSnacks,
                                        isCredit: widget.isCredit,
                                        showAll: false,
                                      );
                                    },
                                    child: Text(
                                      'Show for today',
                                      style: CustomThemeData
                                          .appThemeData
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
                                    onPressed: () => salesOrder.fetchSummary(
                                      isPods: widget.isPods,
                                      isSnacks: widget.isSnacks,
                                      isCredit: widget.isCredit,
                                      showAll: true,
                                    ),
                                    child: Text(
                                      'Show All',
                                      style: CustomThemeData
                                          .appThemeData
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            color: CupertinoColors.white,
                                          ),
                                    ),
                                  ),

                                  IconButton(
                                    icon: Icon(CupertinoIcons.calendar),
                                    onPressed: show,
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
                                  salesOrder.dateSelected(false);

                                  salesOrder.selectedDateRange(
                                    DateTimeRange(
                                      start: DateTime(
                                        DateTime.now().year,
                                        DateTime.now().month,
                                        DateTime.now().day,
                                      ),
                                      end: DateTime.now(),
                                    ),
                                  );

                                  salesOrder.fetchSummary(
                                    isPods: widget.isPods,
                                    isSnacks: widget.isSnacks,
                                    isCredit: widget.isCredit,
                                    showAll: false,
                                  );
                                },
                                child: Text(
                                  'Show for today',
                                  style: CustomThemeData
                                      .appThemeData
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
                                onPressed: () => salesOrder.fetchSummary(
                                  isPods: widget.isPods,
                                  isSnacks: widget.isSnacks,
                                  isCredit: widget.isCredit,
                                  showAll: true,
                                ),
                                child: Text(
                                  'Show All',
                                  style: CustomThemeData
                                      .appThemeData
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(color: CupertinoColors.white),
                                ),
                              ),

                              IconButton(
                                icon: Icon(CupertinoIcons.calendar),
                                onPressed: show,
                              ),
                              IconButton(
                                onPressed: () {
                                  salesOrder.fetchSummary(
                                    isPods: widget.isPods,
                                    isSnacks: widget.isSnacks,
                                    isCredit: widget.isCredit,
                                  );
                                },

                                icon: Icon(CupertinoIcons.refresh),
                              ),
                            ],
                          ),
                ],
              ),

              // day wise seeker
              if (salesOrder.selectedDateRange.value.end
                      .difference(salesOrder.selectedDateRange.value.start)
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
                        salesOrder.dateSelected(false);
                        salesOrder.selectedDateRange(
                          DateTimeRange(
                            start: salesOrder.selectedDateRange.value.start
                                .subtract(Duration(days: 1)),
                            end: salesOrder.selectedDateRange.value.start
                                .subtract(Duration(days: 1)),
                          ),
                        );
                        salesOrder.fetchSummary(
                          isPods: widget.isPods,
                          isSnacks: widget.isSnacks,
                          isCredit: widget.isCredit,
                          showAll: false,
                        );
                      },
                    ),

                    // selected date
                    Text(
                      utcToNepaliString(
                        salesOrder.selectedDateRange.value.start.toString(),
                      ).split(' ')[0],
                      style: CustomThemeData.appThemeData.textTheme.labelSmall,
                    ),

                    // next date
                    IconButton(
                      icon: Icon(
                        CupertinoIcons.forward,
                        color:
                            salesOrder.selectedDateRange.value.end.isBefore(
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
                        if (salesOrder.selectedDateRange.value.end.isBefore(
                          DateTime(
                            DateTime.now().year,
                            DateTime.now().month,
                            DateTime.now().day,
                          ),
                        )) {
                          salesOrder.dateSelected(false);
                          salesOrder.selectedDateRange(
                            DateTimeRange(
                              start: salesOrder.selectedDateRange.value.start
                                  .add(Duration(days: 1)),
                              end: salesOrder.selectedDateRange.value.start.add(
                                Duration(days: 1),
                              ),
                            ),
                          );
                          salesOrder.fetchSummary(
                            isPods: widget.isPods,
                            isSnacks: widget.isSnacks,
                            isCredit: widget.isCredit,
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
                  if (!widget.isCredit &&
                      salesOrder.selectedDateRange.value.end
                              .difference(
                                salesOrder.selectedDateRange.value.start,
                              )
                              .inDays >=
                          1)
                    (salesOrder.loading.value)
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
                                    "${salesOrder.selectedDateRange.value.end.difference(salesOrder.selectedDateRange.value.start).inDays}",
                                    style: CustomThemeData
                                        .appThemeData
                                        .textTheme
                                        .labelLarge,
                                  ),
                                ],
                              ),
                            ),
                          ),
                  (salesOrder.loading.value)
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
                                  (widget.isCredit)
                                      ? 'GROSS CREDIT'
                                      : 'GROSS SALES',
                                ),
                                Text(
                                  'Rs. ${salesOrder.grossSales.toStringAsFixed(2)}',
                                  style: CustomThemeData
                                      .appThemeData
                                      .textTheme
                                      .labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrder.loading.value)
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
                                  (widget.isCredit)
                                      ? 'NET CREDIT'
                                      : 'NET SALES',
                                ),
                                Text(
                                  'Rs. ${salesOrder.netSales.toStringAsFixed(2)}',
                                  style: CustomThemeData
                                      .appThemeData
                                      .textTheme
                                      .labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrder.loading.value)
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
                                  'Rs. ${salesOrder.netProfit.toStringAsFixed(2)}',
                                  style: CustomThemeData
                                      .appThemeData
                                      .textTheme
                                      .labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrder.loading.value)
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
                                  '${salesOrder.totalItems.toString()} (${salesOrder.totalQuantity.toString()})',
                                  style: CustomThemeData
                                      .appThemeData
                                      .textTheme
                                      .labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                  (salesOrder.loading.value)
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
                                  (widget.isCredit)
                                      ? 'TOTAL CREDIT'
                                      : 'TOTAL SALES',
                                ),
                                Text(
                                  salesOrder.filteredSalesOrders.length
                                      .toString(),
                                  style: CustomThemeData
                                      .appThemeData
                                      .textTheme
                                      .labelLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),

              if (!account.isMobile.value)
                Expanded(
                  child: PageView(
                    children: [
                      Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(endIndent: 10, indent: 10),
                          (!widget.isCredit)
                              ? Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // remarks chips
                                    (salesOrder.loading.value)
                                        ? ReportChipsShimmer()
                                        : Wrap(
                                            spacing: 10,
                                            runSpacing: 5,
                                            children: [
                                              for (var r
                                                  in salesOrder.paymentTypeList)
                                                Obx(
                                                  () => ChoiceChip(
                                                    label: Text(
                                                      r,
                                                      style: CustomThemeData
                                                          .appThemeData
                                                          .textTheme
                                                          .bodySmall,
                                                    ),
                                                    selected:
                                                        salesOrder
                                                            .selectedPayment
                                                            .value ==
                                                        getRemark(r),
                                                    onSelected: (v) {
                                                      if (salesOrder
                                                              .selectedPayment
                                                              .value ==
                                                          null) {
                                                        salesOrder
                                                                .selectedPayment =
                                                            (getRemark(r)).obs;
                                                      } else if (salesOrder
                                                              .selectedPayment
                                                              .value !=
                                                          getRemark(r)) {
                                                        salesOrder
                                                            .selectedPayment
                                                            .value = getRemark(
                                                          r,
                                                        );
                                                      } else {
                                                        salesOrder
                                                                .selectedPayment =
                                                            null.obs;
                                                      }

                                                      salesOrder
                                                          .filterSalesOrders(
                                                            remove: !v,
                                                          );

                                                      debugPrint(
                                                        '>> filtered list count: ${salesOrder.filteredSalesOrders.length}',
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
                                          (salesOrder.loading.value)
                                              ? ReportChipsShimmer()
                                              : ChoiceChip(
                                                  label: Text(
                                                    Type.store.name,
                                                    style: CustomThemeData
                                                        .appThemeData
                                                        .textTheme
                                                        .bodyMedium,
                                                  ),
                                                  selected:
                                                      salesOrder
                                                          .selectedType
                                                          .value ==
                                                      Type.store,
                                                  onSelected: (v) {
                                                    if (salesOrder
                                                            .selectedType
                                                            .value ==
                                                        null) {
                                                      salesOrder.selectedType =
                                                          Type.store.obs;
                                                    } else if (salesOrder
                                                            .selectedType
                                                            .value !=
                                                        Type.store) {
                                                      salesOrder
                                                              .selectedType
                                                              .value =
                                                          Type.store;
                                                    } else {
                                                      salesOrder.selectedType =
                                                          null.obs;
                                                    }

                                                    salesOrder
                                                        .filterSalesOrders();
                                                  },
                                                ),

                                          (salesOrder.loading.value)
                                              ? ReportChipsShimmer()
                                              : ChoiceChip(
                                                  label: Text(
                                                    Type.lc.name,
                                                    style: CustomThemeData
                                                        .appThemeData
                                                        .textTheme
                                                        .bodyMedium,
                                                  ),
                                                  selected:
                                                      salesOrder
                                                          .selectedType
                                                          .value ==
                                                      Type.lc,
                                                  onSelected: (v) {
                                                    if (salesOrder
                                                            .selectedType
                                                            .value ==
                                                        null) {
                                                      salesOrder.selectedType =
                                                          Type.lc.obs;
                                                    } else if (salesOrder
                                                            .selectedType
                                                            .value !=
                                                        Type.lc) {
                                                      salesOrder
                                                              .selectedType
                                                              .value =
                                                          Type.lc;
                                                    } else {
                                                      salesOrder.selectedType =
                                                          null.obs;
                                                    }
                                                    salesOrder
                                                        .filterSalesOrders();
                                                  },
                                                ),
                                          (salesOrder.loading.value)
                                              ? ReportChipsShimmer()
                                              : ChoiceChip(
                                                  label: Text(
                                                    Type.delivery.name,
                                                    style: CustomThemeData
                                                        .appThemeData
                                                        .textTheme
                                                        .bodyMedium,
                                                  ),
                                                  selected:
                                                      salesOrder
                                                          .selectedType
                                                          .value ==
                                                      Type.delivery,
                                                  onSelected: (v) {
                                                    if (salesOrder
                                                            .selectedType
                                                            .value ==
                                                        null) {
                                                      salesOrder.selectedType =
                                                          Type.delivery.obs;
                                                    } else if (salesOrder
                                                            .selectedType
                                                            .value !=
                                                        Type.delivery) {
                                                      salesOrder
                                                              .selectedType
                                                              .value =
                                                          Type.delivery;
                                                    } else {
                                                      salesOrder.selectedType =
                                                          null.obs;
                                                    }
                                                    salesOrder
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
                                      (salesOrder.loading.value)
                                          ? ReportChipsShimmer()
                                          : ChoiceChip(
                                              label: Text(
                                                'Cleared',
                                                style: CustomThemeData
                                                    .appThemeData
                                                    .textTheme
                                                    .bodyMedium,
                                              ),
                                              selected:
                                                  salesOrder
                                                          .selectedCredit
                                                          .value !=
                                                      null &&
                                                  salesOrder
                                                          .selectedCredit
                                                          .value ==
                                                      Credits.paid,
                                              onSelected: (v) {
                                                if (v) {
                                                  salesOrder.selectedCredit =
                                                      Credits.paid.obs;
                                                } else {
                                                  salesOrder.selectedCredit =
                                                      null.obs;
                                                }

                                                salesOrder.filterSalesOrders(
                                                  remove: !v,
                                                  isCredit: true,
                                                );
                                              },
                                            ),
                                      (salesOrder.loading.value)
                                          ? ReportChipsShimmer()
                                          : ChoiceChip(
                                              label: Text(
                                                'Pending',
                                                style: CustomThemeData
                                                    .appThemeData
                                                    .textTheme
                                                    .bodyMedium,
                                              ),
                                              selected:
                                                  salesOrder
                                                          .selectedCredit
                                                          .value !=
                                                      null &&
                                                  salesOrder
                                                          .selectedCredit
                                                          .value ==
                                                      Credits.pending,
                                              onSelected: (v) {
                                                if (v) {
                                                  salesOrder.selectedCredit =
                                                      Credits.pending.obs;
                                                } else {
                                                  salesOrder.selectedCredit =
                                                      null.obs;
                                                }
                                                salesOrder.filterSalesOrders(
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
                            (widget.isCredit)
                                ? 'Credit Sales Orders'
                                : 'Sales Orders',
                            style: TextStyle(fontSize: 18),
                          ),

                          // sales order list
                          Expanded(
                            child: Obx(
                              () => (salesOrder.loading.value)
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
                                        itemCount: salesOrder
                                            .filteredSalesOrders
                                            .length,
                                        itemBuilder: (BuildContext context, int orderIndex) {
                                          SalesOrder
                                          salesOrderRecord = salesOrder
                                              .filteredSalesOrders[orderIndex];
                                          return ListTile(
                                            minTileHeight: 40,
                                            onTap: () {
                                              if (widget.isCredit) {
                                                salesOrder.payment(
                                                  getRemark(
                                                    salesOrderRecord.remarks,
                                                  ),
                                                );
                                                if (salesOrder.payment.value ==
                                                    Remarks.others) {
                                                  salesOrder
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
                                                  salesOrder.fetchSummary(
                                                    isPods: widget.isPods,
                                                    isSnacks: widget.isSnacks,
                                                    isCredit: widget.isCredit,
                                                  );
                                                });
                                              }
                                            },
                                            leading: (widget.isCredit)
                                                ? Icon(
                                                    (salesOrderRecord.paid)
                                                        ? Icons.done
                                                        : Icons.error_outline,
                                                  )
                                                : null,
                                            title: Text(
                                              widget.isCredit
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
                                                  itemCount: salesOrder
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
                                                if (!widget.isCredit)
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
                      if (!account.isMobile.value) graphView(),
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
  graphView() {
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
                dataSource: salesOrder.salesOrderItemChartData,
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
              textStyle: CustomThemeData.appThemeData.textTheme.labelMedium!
                  .copyWith(fontWeight: FontWeight.w500),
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
                                style: CustomThemeData
                                    .appThemeData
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
                                '${salesOrder.salesOrderItemChartData[salesOrder.salesOrderItemChartData.indexWhere((e) => e.name == name)].rate} x',
                              ),
                              Text(point.y.toString()),
                              Text(
                                ': ${salesOrder.salesOrderItemChartData[salesOrder.salesOrderItemChartData.indexWhere((e) => e.name == name)].price}/-',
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
