import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:winery_shop/screens/components/loading_animations.dart';
import '../controllers/account.dart';
import '../controllers/expense.dart';
import '../misc/time_conversion.dart';

class ExpensesReport extends StatefulWidget {
  const ExpensesReport({super.key});

  @override
  State<ExpensesReport> createState() => _ExpensesReportState();
}

class _ExpensesReportState extends State<ExpensesReport> {
  Expense expense = Get.put(Expense());
  Account account = Get.find<Account>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    expense.fetchExpenseSummary();
  }

  showCalendar() async {
    await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025, 9, 25),
          lastDate: DateTime.now(),
          currentDate: DateTime.now(),
          saveText: 'Done',
        )
        .then((result) {
          if (result != null) {
            expense.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
            );
            expense.selectedDateRange.value = result;
            expense.fetchExpenseSummary();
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
    Get.delete<Expense>();
  }

  @override
  Widget build(BuildContext context) {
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
                            IconButton(
                              onPressed: showCalendar,
                              icon: Icon(CupertinoIcons.calendar),
                            ),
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
                                      tooltip: 'Show options',
                                    );
                                  },
                              menuChildren: [
                                ListTile(
                                  title: Text(' Show All '),
                                  onTap: () => expense.fetchExpenseSummary(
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

                    // expense summary
                    Wrap(
                      alignment: WrapAlignment.center,
                      runSpacing: 20,
                      spacing: 20,
                      children: [
                        // days count
                        expense.loading.value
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
                                        (expense.dateSelected.value)
                                            ? '${expense.selectedDateRange.value.duration.inDays + 1}'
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
                        expense.loading.value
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
                                        'Rs. ${expense.netOut.toStringAsFixed(2)}',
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
                        expense.loading.value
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
                                        expense.totalItems.toString(),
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
                        expense.loading.value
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
                                        expense.expenseList.length.toString(),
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
                          expense.dateSelected.value
                              ? Expanded(
                                  child: Text(
                                    (expense.selectedDateRange.value.start
                                            .isAtSameMomentAs(
                                              expense
                                                  .selectedDateRange
                                                  .value
                                                  .end,
                                            ))
                                        ? 'Summary for ${DateFormat.yMMMMd('en_US').format(expense.selectedDateRange.value.start)}'
                                        : 'Summary for ${DateFormat.yMMMMd('en_US').format(expense.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(expense.selectedDateRange.value.end)}',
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
                            itemCount: expense.expenseList.length,
                            shrinkWrap: true,
                            itemBuilder: (BuildContext context, int index) {
                              return ListTile(
                                title: Text(
                                  'Dealer: ${expense.expenseList[index].dealer}',
                                ),
                                trailing: Text(
                                  textAlign: TextAlign.center,
                                  full24To12(
                                    expense.expenseList[index].createdAt
                                        .toString(),
                                  ).replaceFirst(' ', '\n'),
                                ),
                                subtitle: Text(
                                  'Bill number: ${expense.expenseList[index].billNumber}\nNet Total: Rs ${expense.expenseList[index].netTotal}/-',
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
