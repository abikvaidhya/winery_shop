import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/expense.dart';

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
    expense.fetchSummary();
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
            expense.dateRange.value = result;
            expense.fetchSummary();
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expense Report'),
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
                child: Column(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 160,
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              height: 130,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 10,
                                children: [
                                  Text('Total Days'),
                                  Text(
                                    '${expense.dateRange.value.duration.inDays + 1}',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              height: 130,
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
                          ),
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              height: 130,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 10,
                                children: [
                                  Text('Total Items Consumed'),
                                  Text(
                                    '${expense.totalItems.toString()} (${expense.totalQuantity.toString()})',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              height: 130,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 10,
                                children: [
                                  Text('Total Expenses Count'),
                                  Text(expense.expenseList.length.toString()),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(endIndent: 10, indent: 10),
                    Text(' Expenses', style: TextStyle(fontSize: 18)),
                    // Divider(endIndent: 20, indent: 20),
                    Expanded(
                      child: ListView.separated(
                        itemCount: expense.expenseList.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dealer: ${expense.expenseList[index].dealer.value}\nBill number: ${expense.expenseList[index].billNumber.value}\nNet Total: Rs ${expense.expenseList[index].netTotal.value}/-',
                              ),
                            ],
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return Divider(indent: 20, endIndent: 30);
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
