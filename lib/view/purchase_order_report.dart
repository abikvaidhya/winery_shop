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

class PurchaseOrderReport extends StatelessWidget {
  PurchaseOrderReport({
    super.key,
    this.isPods = false,
    this.isSnacks = false,
    this.isLamachour = false,
    this.dealer,
  });

  final bool isPods, isSnacks, isLamachour;
  final String? dealer;

  // purchase controller
  final PurchaseOrder purchaseOrderController = Get.put(PurchaseOrder());

  // account controller
  final controller_account.Account accountController =
      Get.find<controller_account.Account>();

  show(BuildContext context) async {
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
            purchaseOrderController.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
            );
            purchaseOrderController.selectedDateRange.value = result;
            purchaseOrderController.fetchSummary(
              isPods: isPods,
              isSnacks: isSnacks,
              isLamachour: isLamachour,
            );
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  Widget build(BuildContext context) {
    purchaseOrderController.fetchSummary(
      isPods: isPods,
      isSnacks: isSnacks,
      isLamachour: isLamachour,
      dealer: dealer,
    );

    return Scaffold(
      appBar: (accountController.isMobile.value)
          ? AppBar(
              title: Text(
                (isLamachour)
                    ? "SUPPLY ORDER REPORT"
                    : 'PURCHASE ORDER REPORT${(isPods) ? " (PODs)" : ""}',
                maxLines: 2,
                style: customThemeData(context).textTheme.labelMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.white,
                ),
              ),
            )
          : null,
      floatingActionButton: (accountController.isMobile.value)
          ? IconButton(
              onPressed: () => purchaseOrderController.fetchSummary(
                isPods: isPods,
                isSnacks: isSnacks,
                isLamachour: isLamachour,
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
                          if (!accountController.isMobile.value)
                            Row(
                              spacing: 10,
                              children: [
                                IconButton(
                                  onPressed: Get.back,
                                  icon: Icon(CupertinoIcons.back),
                                ),
                                Text(
                                  (isLamachour)
                                      ? "SUPPLY ORDER REPORT"
                                      : 'PURCHASE ORDER REPORT${(isPods) ? " (PODs)" : ""}',
                                  maxLines: 2,
                                  style: customThemeData(context)
                                      .textTheme
                                      .displaySmall!
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          if (dealer == null)
                            (accountController.isMobile.value)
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
                                          purchaseOrderController.dateSelected(
                                            true,
                                          );

                                          purchaseOrderController
                                              .selectedDateRange(
                                                DateTimeRange(
                                                  start: DateTime(
                                                    DateTime.now().year,
                                                    DateTime.now().month,
                                                    DateTime.now().day,
                                                  ),
                                                  end: DateTime.now(),
                                                ),
                                              );

                                          purchaseOrderController.fetchSummary(
                                            isPods: isPods,
                                            isSnacks: isSnacks,
                                            isLamachour: isLamachour,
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
                                        child: Text(
                                          'Show All',
                                          style: customThemeData(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(color: Colors.white),
                                        ),
                                        onPressed: () => purchaseOrderController
                                            .fetchSummary(
                                              isPods: isPods,
                                              isSnacks: isSnacks,
                                              isLamachour: isLamachour,
                                              showAll: true,
                                            ),
                                      ),
                                      IconButton(
                                        onPressed: () => show(context),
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
                                          purchaseOrderController.dateSelected(
                                            true,
                                          );

                                          purchaseOrderController
                                              .selectedDateRange(
                                                DateTimeRange(
                                                  start: DateTime(
                                                    DateTime.now().year,
                                                    DateTime.now().month,
                                                    DateTime.now().day,
                                                  ),
                                                  end: DateTime.now(),
                                                ),
                                              );

                                          purchaseOrderController.fetchSummary(
                                            isPods: isPods,
                                            isSnacks: isSnacks,
                                            isLamachour: isLamachour,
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
                                        child: Text(
                                          'Show All',
                                          style: customThemeData(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(color: Colors.white),
                                        ),
                                        onPressed: () => purchaseOrderController
                                            .fetchSummary(
                                              isPods: isPods,
                                              isSnacks: isSnacks,
                                              isLamachour: isLamachour,
                                              showAll: true,
                                            ),
                                      ),
                                      IconButton(
                                        onPressed: () => show(context),
                                        icon: Icon(CupertinoIcons.calendar),
                                      ),
                                      IconButton(
                                        onPressed: () => purchaseOrderController
                                            .fetchSummary(
                                              isPods: isPods,
                                              isSnacks: isSnacks,
                                              isLamachour: isLamachour,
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
                                purchaseOrderController.dateSelected.value
                                    ? Expanded(
                                        child: Text(
                                          (purchaseOrderController
                                                  .selectedDateRange
                                                  .value
                                                  .start
                                                  .isAtSameMomentAs(
                                                    purchaseOrderController
                                                        .selectedDateRange
                                                        .value
                                                        .end,
                                                  ))
                                              ? 'Summary for ${DateFormat.yMMMMd('en_US').format(purchaseOrderController.selectedDateRange.value.start)}'
                                              : 'Summary for ${DateFormat.yMMMMd('en_US').format(purchaseOrderController.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(purchaseOrderController.selectedDateRange.value.end)}',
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
                              if (dealer == null)
                                purchaseOrderController.loading.value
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
                                                "${purchaseOrderController.selectedDateRange.value.end.difference(purchaseOrderController.selectedDateRange.value.start).inDays}",
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                              purchaseOrderController.loading.value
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
                                              'Rs. ${purchaseOrderController.netOut.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                              purchaseOrderController.loading.value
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
                                              '${purchaseOrderController.totalItems.toString()} (${purchaseOrderController.totalQuantity.toString()})',

                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                              purchaseOrderController.loading.value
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
                                              purchaseOrderController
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
                            if (!isLamachour && !isPods && dealer == null)
                              Wrap(
                                spacing: 10,
                                runSpacing: 5,
                                children: [
                                  for (var vendor
                                      in purchaseOrderController.vendorList)
                                    Obx(
                                      () =>
                                          purchaseOrderController.loading.value
                                          ? ReportChipsShimmer()
                                          : ChoiceChip(
                                              label: Text(
                                                vendor,
                                                style: customThemeData(
                                                  context,
                                                ).textTheme.bodyLarge,
                                              ),
                                              selected:
                                                  vendor ==
                                                  purchaseOrderController
                                                      .selectedVendor
                                                      .value,
                                              onSelected: (v) {
                                                purchaseOrderController
                                                    .selectedVendor(vendor);
                                                purchaseOrderController
                                                    .filterPurchaseOrderList(
                                                      add: v,
                                                    );
                                              },
                                            ),
                                    ),
                                ],
                              ),

                            // purchase list
                            purchaseOrderController.loading.value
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
                                    itemCount: purchaseOrderController
                                        .filteredPurchaseOrders
                                        .length,
                                    shrinkWrap: true,
                                    itemBuilder: (BuildContext context, int index) {
                                      return ListTile(
                                        onTap: () => Get.to(
                                          () => screen_purchase_order.PurchaseOrder(
                                            purchaseOrder: purchaseOrderController
                                                .filteredPurchaseOrders[index],
                                            isLamachour: isLamachour,
                                          ),
                                        ),
                                        leading: (isLamachour || isPods)
                                            ? null
                                            : (purchaseOrderController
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
                                          'Bill number: ${purchaseOrderController.filteredPurchaseOrders[index].billNumber}',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                        trailing: Text(
                                          (isLamachour || isPods)
                                              ? "Supply date\n${purchaseOrderController.filteredPurchaseOrders[index].createdAt.toString().split(' ')[0]}"
                                              : "Invoice date: ${purchaseOrderController.filteredPurchaseOrders[index].createdAt.toString().split(' ')[0]}\nDue date: ${purchaseOrderController.filteredPurchaseOrders[index].paymentDate.toString().split(' ')[0]}",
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
                                            if (!isLamachour)
                                              Text(
                                                purchaseOrderController
                                                    .filteredPurchaseOrders[index]
                                                    .dealer,
                                              ),
                                            Text(
                                              '${purchaseOrderController.filteredPurchaseOrders[index].items.length} item(s)',
                                            ),
                                            Text(
                                              'Net Total: Rs ${purchaseOrderController.filteredPurchaseOrders[index].netTotal}/-',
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
