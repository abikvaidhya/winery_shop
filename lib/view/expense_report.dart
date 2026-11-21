import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../controllers/account.dart';
import '../controllers/expense.dart';
import '../misc/time_conversion.dart';
import '../view/components/loading_animations.dart';

class ExpensesReport extends StatelessWidget {
  ExpensesReport({super.key});

  final Expense expenseController = Get.put(Expense());

  final Account accountController = Get.find<Account>();

  showCalendar(BuildContext context) async {
    await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025, 9, 25),
          lastDate: DateTime.now(),
          currentDate: DateTime.now(),
          saveText: 'Done',
        )
        .then((result) {
          if (result != null) {
            expenseController.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
            );
            expenseController.selectedDateRange.value = result;
            expenseController.fetchExpenseSummary();
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  Widget build(BuildContext context) {
    expenseController.fetchExpenseSummary();

    return Scaffold(
      body: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        margin: EdgeInsets.all(10),
        child: ResponsiveBuilder(
          builder: (BuildContext context, SizingInformation screen) => Obx(
            () => Padding(
              padding: const EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: Column(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          spacing: 10,
                          children: [
                            // if (account.isMobile.value)
                            IconButton(
                              onPressed: Get.back,
                              icon: Icon(CupertinoIcons.back),
                            ),
                            Text(
                              'EXPENSE REPORT',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                // color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        Row(
                          spacing: 10,
                          children: [
                            GestureDetector(
                              onTap: () => expenseController
                                  .fetchExpenseSummary(showAll: true),
                              child: Text('Show All'),
                            ),
                            IconButton(
                              onPressed: () => showCalendar(context),
                              icon: Icon(CupertinoIcons.calendar),
                            ),
                            IconButton(
                              onPressed: () =>
                                  expenseController.fetchExpenseSummary(
                                    // showAll: true,
                                  ),
                              icon: Icon(CupertinoIcons.refresh),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // expense summary
                    Wrap(
                      alignment: WrapAlignment.center,
                      runSpacing: 20,
                      spacing: 20,
                      children: [
                        // days count
                        expenseController.loading.value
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
                                      Text('Day(s)'),
                                      Text(
                                        (expenseController.dateSelected.value)
                                            ? '${expenseController.selectedDateRange.value.duration.inDays + 1}'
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

                        // net expense
                        expenseController.loading.value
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
                                      Text('Net Expense'),
                                      Text(
                                        'Rs. ${expenseController.netOut.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                        // total payments
                        expenseController.loading.value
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
                                      Text('Total Payments'),
                                      Text(
                                        expenseController.totalItems.toString(),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                        // total expense count
                        expenseController.loading.value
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
                                      Text('Total Expense Count'),
                                      Text(
                                        expenseController.expenseList.length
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

                    // header
                    Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          expenseController.dateSelected.value
                              ? Expanded(
                                  child: Text(
                                    (expenseController
                                            .selectedDateRange
                                            .value
                                            .start
                                            .isAtSameMomentAs(
                                              expenseController
                                                  .selectedDateRange
                                                  .value
                                                  .end,
                                            ))
                                        ? 'Summary for ${DateFormat.yMMMMd('en_US').format(expenseController.selectedDateRange.value.start)}'
                                        : 'Summary for ${DateFormat.yMMMMd('en_US').format(expenseController.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(expenseController.selectedDateRange.value.end)}',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                )
                              : Text(
                                  'Summary for this month',
                                  style: TextStyle(
                                    // fontSize: 18,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey,
                                  ),
                                ),
                        ],
                      ),
                    ),

                    // expenses report
                    if (screen.isDesktop || screen.isLarge || screen.isTablet)
                      Column(
                        spacing: 10,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(endIndent: 10, indent: 10),
                          Text(' Expenses', style: TextStyle(fontSize: 18)),
                          ListView.separated(
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: expenseController.expenseList.length,
                            shrinkWrap: true,
                            itemBuilder: (BuildContext context, int index) {
                              return ListTile(
                                title: Text(
                                  'Dealer: ${expenseController.expenseList[index].dealer}',
                                ),
                                trailing: Text(
                                  textAlign: TextAlign.center,
                                  full24To12(
                                    expenseController
                                        .expenseList[index]
                                        .createdAt
                                        .toString(),
                                  ).replaceFirst(' ', '\n'),
                                ),
                                subtitle: Text(
                                  'Bill number: ${expenseController.expenseList[index].billNumber}\nNet Total: Rs ${expenseController.expenseList[index].netTotal}/-',
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) {
                                  return Divider(indent: 20, endIndent: 30);
                                },
                          ),
                        ],
                      ),

                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
