import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../controllers/expense.dart';
import '../misc/time_conversion.dart';

class ExpensesReport extends StatefulWidget {
  const ExpensesReport({super.key});

  @override
  State<ExpensesReport> createState() => _ExpensesReportState();
}

class _ExpensesReportState extends State<ExpensesReport> {
  Expense expense = Get.put(Expense());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    expense.fetchExpenseSummary();
  }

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
      appBar: AppBar(
        title: Text('Expense Report'),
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
                onTap: () => expense.fetchExpenseSummary(showAll: true),
              ),
              ListTile(onTap: show, title: Text(' Pick date ')),
            ],
          ),
        ],
      ),
      body: ResponsiveBuilder(
        builder: (BuildContext context, SizingInformation screen) => Obx(
          () => expense.loading.value
              ? Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: 20,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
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
                                          'Summary for today',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                ],
                              ),
                            ),

                            // expense summary
                            Wrap(
                              children: [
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
                                      Text(
                                        (expense.dateSelected.value)
                                            ? '${expense.selectedDateRange.value.duration.inDays + 1}'
                                            : '1',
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
                                      Text('Net Expense'),
                                      Text(
                                        'Rs. ${expense.netOut.toStringAsFixed(2)}',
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
                                      Text('Total Payments'),
                                      Text(expense.totalItems.toString()),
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
                                      Text('Total Expense Count'),
                                      Text(expense.expenseList.length.toString()),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Divider(endIndent: 10, indent: 10),
                          ],
                        ),

                        // expenses report
                        if (screen.isDesktop || screen.isLarge || screen.isTablet)
                          Column(
                            spacing: 10,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
    );
  }
}
