import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:universal_platform/universal_platform.dart';
import '../controllers/expense.dart';
import '../misc/time_conversion.dart';

class AssetsReport extends StatefulWidget {
  const AssetsReport({super.key, this.isFixed = false});

  final bool isFixed;

  @override
  State<AssetsReport> createState() => _AssetsReportState();
}

class _AssetsReportState extends State<AssetsReport> {
  Expense expense = Get.put(Expense());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    expense.fetchAssetsSummary(isFixed: widget.isFixed);
  }

  show() async {
    await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025, 9, 01),
          lastDate: DateTime.now(),
          currentDate: DateTime.now(),
          saveText: 'Done',
        )
        .then((result) {
          if (result != null) {
            expense.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString().split(' ')[0]} - ${result.end.toString().split(' ')[0]}',
            );
            expense.selectedDateRange.value = result;
            expense.fetchAssetsSummary(isFixed: widget.isFixed);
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
        title: Text(
          (widget.isFixed) ? 'Fixed Assets Report' : 'Current Assets Report',
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: show, icon: Icon(Icons.calendar_month)),
        ],
      ),
      body: Obx(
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

                          // summary header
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
                                    Text('Net Cost'),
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
                                    Text('Total Assets'),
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
                                    Text('Total Assets Count'),
                                    Text(expense.expenseList.length.toString()),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Divider(endIndent: 10, indent: 10),
                        ],
                      ),

                      // summary
                      if (UniversalPlatform.isWeb ||
                          UniversalPlatform.isDesktopOrWeb)
                        Column(
                          spacing: 10,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Assets', style: TextStyle(fontSize: 18)),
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
    );
  }
}
