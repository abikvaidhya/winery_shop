import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:winery_shop/view/components/loading_animations.dart';
import '../controllers/account.dart' as controller_account;
import '../controllers/purchase_order.dart';
import '../misc/custom_theme_data.dart';
import '../view/purchase_order.dart' as screen_purchase_order;

class PurchaseOrderReport extends StatefulWidget {
  const PurchaseOrderReport({
    super.key,
    this.isPods = false,
    this.isSnacks = false,
    this.isLamachour = false,
    this.dealer,
  });

  final bool isPods, isSnacks, isLamachour;
  final String? dealer;

  @override
  State<PurchaseOrderReport> createState() => _PurchaseOrderReportState();
}

class _PurchaseOrderReportState extends State<PurchaseOrderReport> {
  PurchaseOrder purchaseOrder = Get.put(PurchaseOrder());
  controller_account.Account account =
      Get.find<controller_account.Account>(); // account controller

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    purchaseOrder.fetchSummary(
      isPods: widget.isPods,
      isSnacks: widget.isSnacks,
      isLamachour: widget.isLamachour,
      dealer: widget.dealer,
    );
  }

  show() async {
    await showDateRangePicker(
          context: context,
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
            purchaseOrder.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
            );
            purchaseOrder.selectedDateRange.value = result;
            purchaseOrder.fetchSummary(
              isPods: widget.isPods,
              isSnacks: widget.isSnacks,
              isLamachour: widget.isLamachour,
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
    Get.delete<PurchaseOrder>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (account.isMobile.value)
          ? AppBar(
              title: Text(
                (widget.isLamachour)
                    ? "SUPPLY ORDER REPORT"
                    : 'PURCHASE ORDER REPORT${(widget.isPods) ? " (PODs)" : ""}',
                maxLines: 2,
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
              onPressed: () => purchaseOrder.fetchSummary(
                isPods: widget.isPods,
                isSnacks: widget.isSnacks,
                isLamachour: widget.isLamachour,
              ),
              icon: Icon(CupertinoIcons.refresh),
            )
          : null,
      body: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        margin: EdgeInsets.all(10),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: ResponsiveBuilder(
            builder: (context, screen) {
              return Obx(
                () => SingleChildScrollView(
                  child: Column(
                    spacing: 20,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                                  (widget.isLamachour)
                                      ? "SUPPLY ORDER REPORT"
                                      : 'PURCHASE ORDER REPORT${(widget.isPods) ? " (PODs)" : ""}',
                                  maxLines: 2,
                                  style: CustomThemeData
                                      .appThemeData
                                      .textTheme
                                      .displaySmall!
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          if (widget.dealer == null)
                            (account.isMobile.value)
                                ? Row(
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
                                          purchaseOrder.dateSelected(true);

                                          purchaseOrder.selectedDateRange(
                                            DateTimeRange(
                                              start: DateTime(
                                                DateTime.now().year,
                                                DateTime.now().month,
                                                DateTime.now().day,
                                              ),
                                              end: DateTime.now(),
                                            ),
                                          );

                                          purchaseOrder.fetchSummary(
                                            isPods: widget.isPods,
                                            isSnacks: widget.isSnacks,
                                            isLamachour: widget.isLamachour,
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
                                        child: Text(
                                          'Show All',
                                          style: CustomThemeData
                                              .appThemeData
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(color: Colors.white),
                                        ),
                                        onPressed: () =>
                                            purchaseOrder.fetchSummary(
                                              isPods: widget.isPods,
                                              isSnacks: widget.isSnacks,
                                              isLamachour: widget.isLamachour,
                                              showAll: true,
                                            ),
                                      ),
                                      IconButton(
                                        onPressed: show,
                                        icon: Icon(CupertinoIcons.calendar),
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
                                          purchaseOrder.dateSelected(true);

                                          purchaseOrder.selectedDateRange(
                                            DateTimeRange(
                                              start: DateTime(
                                                DateTime.now().year,
                                                DateTime.now().month,
                                                DateTime.now().day,
                                              ),
                                              end: DateTime.now(),
                                            ),
                                          );

                                          purchaseOrder.fetchSummary(
                                            isPods: widget.isPods,
                                            isSnacks: widget.isSnacks,
                                            isLamachour: widget.isLamachour,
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
                                        child: Text(
                                          'Show All',
                                          style: CustomThemeData
                                              .appThemeData
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(color: Colors.white),
                                        ),
                                        onPressed: () =>
                                            purchaseOrder.fetchSummary(
                                              isPods: widget.isPods,
                                              isSnacks: widget.isSnacks,
                                              isLamachour: widget.isLamachour,
                                              showAll: true,
                                            ),
                                      ),
                                      IconButton(
                                        onPressed: show,
                                        icon: Icon(CupertinoIcons.calendar),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            purchaseOrder.fetchSummary(
                                              isPods: widget.isPods,
                                              isSnacks: widget.isSnacks,
                                              isLamachour: widget.isLamachour,
                                            ),
                                        icon: Icon(CupertinoIcons.refresh),
                                      ),
                                    ],
                                  ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        spacing: 10,
                        children: [
                          // header
                          Obx(
                            () => Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                purchaseOrder.dateSelected.value
                                    ? Expanded(
                                        child: Text(
                                          (purchaseOrder
                                                  .selectedDateRange
                                                  .value
                                                  .start
                                                  .isAtSameMomentAs(
                                                    purchaseOrder
                                                        .selectedDateRange
                                                        .value
                                                        .end,
                                                  ))
                                              ? 'Summary for ${DateFormat.yMMMMd('en_US').format(purchaseOrder.selectedDateRange.value.start)}'
                                              : 'Summary for ${DateFormat.yMMMMd('en_US').format(purchaseOrder.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(purchaseOrder.selectedDateRange.value.end)}',
                                          style: TextStyle(fontSize: 18),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      )
                                    : Text(
                                        'Summary',
                                        style: TextStyle(fontSize: 18),
                                      ),
                              ],
                            ),
                          ),

                          // purchase report summary
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 20,
                            runSpacing: 20,
                            children: [
                              if (widget.dealer == null)
                                purchaseOrder.loading.value
                                    ? ReportHeaderTileShimmer()
                                    : Card(
                                        margin: EdgeInsets.zero,
                                        color: Colors.brown.shade100,
                                        child: SizedBox(
                                          height: 100,
                                          width: 200,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            spacing: 10,
                                            children: [
                                              Text('Day(s)'),
                                              Text(
                                                "${purchaseOrder.selectedDateRange.value.end.difference(purchaseOrder.selectedDateRange.value.start).inDays}",
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              purchaseOrder.loading.value
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.zero,
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text('Net Purchase'),
                                            Text(
                                              'Rs. ${purchaseOrder.netOut.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                              purchaseOrder.loading.value
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.zero,
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text('Total Items Bought'),
                                            Text(
                                              '${purchaseOrder.totalItems.toString()} (${purchaseOrder.totalQuantity.toString()})',

                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                              purchaseOrder.loading.value
                                  ? ReportHeaderTileShimmer()
                                  : Card(
                                      margin: EdgeInsets.zero,
                                      color: Colors.brown.shade100,
                                      child: SizedBox(
                                        height: 100,
                                        width: 200,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          spacing: 10,
                                          children: [
                                            Text('Total Purchase Count'),
                                            Text(
                                              purchaseOrder
                                                  .filteredPurchaseOrders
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
                            ],
                          ),
                        ],
                      ),

                      // purchase order list
                      if (screen.isDesktop || screen.isLarge || screen.isTablet)
                        Column(
                          spacing: 10,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(endIndent: 10, indent: 10),
                            Text(
                              ' Purchase Orders',
                              style: TextStyle(fontSize: 18),
                            ),

                            // vendor chips
                            if (!widget.isLamachour &&
                                !widget.isPods &&
                                widget.dealer == null)
                              Wrap(
                                spacing: 10,
                                runSpacing: 5,
                                children: [
                                  for (var vendor in purchaseOrder.vendorList)
                                    Obx(
                                      () => purchaseOrder.loading.value
                                          ? ReportChipsShimmer()
                                          : ChoiceChip(
                                              label: Text(
                                                vendor,
                                                style: CustomThemeData
                                                    .appThemeData
                                                    .textTheme
                                                    .bodyLarge,
                                              ),
                                              selected:
                                                  vendor ==
                                                  purchaseOrder
                                                      .selectedVendor
                                                      .value,
                                              onSelected: (v) {
                                                purchaseOrder.selectedVendor(
                                                  vendor,
                                                );
                                                purchaseOrder
                                                    .filterPurchaseOrderList(
                                                      add: v,
                                                    );
                                              },
                                            ),
                                    ),
                                ],
                              ),

                            // purchase list
                            purchaseOrder.loading.value
                                ? ListView.separated(
                                    physics: NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.only(bottom: 20),
                                    shrinkWrap: true,
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                          return Divider(
                                            indent: 20,
                                            endIndent: 30,
                                          );
                                        },
                                    itemCount: 7,
                                    itemBuilder:
                                        (BuildContext context, int index) =>
                                            ListTileShimmer(),
                                  )
                                : ListView.separated(
                                    physics: NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.only(bottom: 20),
                                    itemCount: purchaseOrder
                                        .filteredPurchaseOrders
                                        .length,
                                    shrinkWrap: true,
                                    itemBuilder: (BuildContext context, int index) {
                                      return ListTile(
                                        onTap: () => Get.to(
                                          () => screen_purchase_order.PurchaseOrder(
                                            purchaseOrder: purchaseOrder
                                                .filteredPurchaseOrders[index],
                                            isLamachour: widget.isLamachour,
                                          ),
                                        ),
                                        leading:
                                            (widget.isLamachour ||
                                                widget.isPods)
                                            ? null
                                            : (purchaseOrder
                                                  .filteredPurchaseOrders[index]
                                                  .paid)
                                            ? Icon(
                                                Icons.done_all,
                                                color: Colors.green,
                                              )
                                            : Icon(
                                                Icons.error_outline,
                                                color: Colors.red,
                                              ),
                                        title: Text(
                                          'Bill number: ${purchaseOrder.filteredPurchaseOrders[index].billNumber}',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                        trailing: Text(
                                          (widget.isLamachour || widget.isPods)
                                              ? "Supply date\n${purchaseOrder.filteredPurchaseOrders[index].createdAt.toString().split(' ')[0]}"
                                              : "Invoice date: ${purchaseOrder.filteredPurchaseOrders[index].createdAt.toString().split(' ')[0]}\nDue date: ${purchaseOrder.filteredPurchaseOrders[index].paymentDate.toString().split(' ')[0]}",
                                          style: TextStyle(
                                            // fontSize: 16,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 10,
                                          children: [
                                            if (!widget.isLamachour)
                                              Text(
                                                purchaseOrder
                                                    .filteredPurchaseOrders[index]
                                                    .dealer,
                                              ),
                                            Text(
                                              '${purchaseOrder.filteredPurchaseOrders[index].items.length} item(s)',
                                            ),
                                            Text(
                                              'Net Total: Rs ${purchaseOrder.filteredPurchaseOrders[index].netTotal}/-',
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
                          ],
                        ),

                      SizedBox(height: 40),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
