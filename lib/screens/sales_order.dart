import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/sales_order.dart'
    as sales_order_controller;

class SalesOrder extends StatefulWidget {
  const SalesOrder({super.key});

  @override
  State<SalesOrder> createState() => _SalesOrderState();
}

class _SalesOrderState extends State<SalesOrder> {
  sales_order_controller.SalesOrder salesOrder = Get.put(
    sales_order_controller.SalesOrder(),
  );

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
            debugPrint(
              '>> range: ${result.start.toString()} - ${result.end.toString()}',
            );
            salesOrder.selectedDateRange.value = result;
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sales Order'), centerTitle: true),
      floatingActionButton: IconButton(
        onPressed: show,
        icon: Icon(Icons.calendar_month),
      ),
      body: const Placeholder(),
    );
  }
}
