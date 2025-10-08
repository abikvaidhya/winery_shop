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
    expense.fetchReport();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Expense Report'), centerTitle: true),
      body: Obx(
        () => expense.loading.value
            ? Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Column(
                  spacing: 10,
                  children: [
                    // Text('Net Total: ${}')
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
