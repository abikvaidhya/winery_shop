import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:winery_shop/controllers/account.dart';
import '../controllers/cart.dart';
import '../misc/enums.dart';
import '../screens/components/loading_animations.dart';
import '../screens/credit.dart';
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

  @override
  initState() {
    super.initState();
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
        )
        .then((result) {
          if (result != null) {
            salesOrder.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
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
      body: PageView(
        children: [summaryView(), if (!account.isMobile.value) graphView()],
      ),
    );
  }

  // summary overview
  summaryView() {
    return ResponsiveBuilder(
      builder: (context, screen) {
        return SingleChildScrollView(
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 20,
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
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    // header
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      spacing: 10,
                      children: [
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.start,
                        //   children: [
                        //     salesOrder.dateSelected.value
                        //         ? Expanded(
                        //             child: Text(
                        //               (salesOrder.selectedDateRange.value!.start
                        //                       .isAtSameMomentAs(
                        //                         salesOrder
                        //                             .selectedDateRange
                        //                             .value!
                        //                             .end,
                        //                       ))
                        //                   ? 'Summary for ${DateFormat.yMMMMd('en_US').format(salesOrder.selectedDateRange.value!.start)}'
                        //                   : 'Summary for ${DateFormat.yMMMMd('en_US').format(salesOrder.selectedDateRange.value!.start)} to ${DateFormat.yMMMMd('en_US').format(salesOrder.selectedDateRange.value!.end)}',
                        //               style: TextStyle(fontSize: 18),
                        //             ),
                        //           )
                        //         : Text(
                        //             (!widget.isCredit)
                        //                 ? 'Summary for today'
                        //                 : 'Credit summary',
                        //             style: TextStyle(fontSize: 18),
                        //           ),
                        //   ],
                        // ),

                        // sales order summary
                        Wrap(
                          // alignment: WrapAlignment.center,
                          // crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: 20,
                          spacing: 20,
                          children: [
                            if (!widget.isCredit)
                              Center(
                                child: (salesOrder.loading.value)
                                    ? ReportHeaderTileShimmer()
                                    : Card(
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text('DAY(S)'),
                                            Text(
                                              (salesOrder.dateSelected.value)
                                                  ? '${salesOrder.selectedDateRange.value!.duration.inDays + 1}'
                                                  : '1',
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
                            Center(
                              child: (salesOrder.loading.value)
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.symmetric(horizontal: 5),
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text(
                                              (widget.isCredit)
                                                  ? 'GROSS CREDIT'
                                                  : 'GROSS SALES',
                                            ),
                                            Text(
                                              'Rs. ${salesOrder.grossSales.toStringAsFixed(2)}',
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
                            Center(
                              child: (salesOrder.loading.value)
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.symmetric(horizontal: 5),
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text(
                                              (widget.isCredit)
                                                  ? 'NET CREDIT'
                                                  : 'NET SALES',
                                            ),
                                            Text(
                                              'Rs. ${salesOrder.netSales.toStringAsFixed(2)}',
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
                            Center(
                              child: (salesOrder.loading.value)
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.symmetric(horizontal: 5),
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text('PROFIT'),
                                            Text(
                                              'Rs. ${salesOrder.netProfit.toStringAsFixed(2)}',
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
                            Center(
                              child: (salesOrder.loading.value)
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.symmetric(horizontal: 5),
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text('ITEMS SOLD'),
                                            Text(
                                              '${salesOrder.totalItems.toString()} (${salesOrder.totalQuantity.toString()})',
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
                            Center(
                              child: (salesOrder.loading.value)
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.symmetric(horizontal: 5),
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text(
                                              (widget.isCredit)
                                                  ? 'TOTAL CREDIT'
                                                  : 'TOTAL SALES',
                                            ),
                                            Text(
                                              salesOrder
                                                  .filteredSalesOrders
                                                  .length
                                                  .toString(),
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
                          ],
                        ),
                      ],
                    ),

                    if (screen.isDesktop || screen.isLarge || screen.isTablet)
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
                                                    label: Text(r),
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
                                                  label: Text(Type.store.name),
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
                                                  label: Text(Type.lc.name),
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
                                              label: Text('Cleared'),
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
                                              label: Text('Pending'),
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
                          Text(
                            (widget.isCredit)
                                ? 'Credit Sales Orders'
                                : 'Sales Orders',
                            style: TextStyle(fontSize: 18),
                          ),

                          // sales order list
                          Obx(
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
                                : ListView.separated(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount:
                                        salesOrder.filteredSalesOrders.length,
                                    itemBuilder: (BuildContext context, int orderIndex) {
                                      SalesOrder salesOrderRecord = salesOrder
                                          .filteredSalesOrders[orderIndex];
                                      return ListTile(
                                        minTileHeight: 50,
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
                                                creditOrder: salesOrderRecord,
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
                                            Text(
                                              'Remarks : ${salesOrderRecord.remarks} | ${salesOrderRecord.type}',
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
                                              full24To12(
                                                salesOrderRecord.createdAt
                                                    .toString(),
                                              ).replaceFirst(' ', '\n'),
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
                        ],
                      ),

                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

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
              // CircularChartAnnotation(
              //   widget: const Text(
              //     '62%',
              //     style: TextStyle(color: Color.fromRGBO(0, 0, 0, 0.5), fontSize: 25),
              //   ),
              // ),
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
                yValueMapper: (ChartData data, _) => data.value,
                dataLabelMapper: (ChartData data, _) => data.name,
                animationDuration: 200,
                radius: '70%',
              ),
            ],
            title: ChartTitle(text: 'Items sold'),

            legend: Legend(
              isVisible: true,
              isResponsive: true,
              legendItemBuilder:
                  (String name, dynamic series, dynamic point, int index) {
                    return SizedBox(
                      // height: 20,
                      // width: 10,
                      child: Text(
                        '${point.x.toString()} : ${point.y.toString()}',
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
