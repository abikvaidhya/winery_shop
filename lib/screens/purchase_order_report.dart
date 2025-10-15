import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/purchase_order.dart';
import '../screens/purchase_order.dart' as screen_purchase_order;

class PurchaseOrderReport extends StatefulWidget {
  const PurchaseOrderReport({super.key});

  @override
  State<PurchaseOrderReport> createState() => _PurchaseOrderReportState();
}

class _PurchaseOrderReportState extends State<PurchaseOrderReport> {
  PurchaseOrder purchaseOrder = Get.put(PurchaseOrder());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    purchaseOrder.fetchSummary();
  }

  show() async {
    await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025, 9, 1),
          lastDate: DateTime.now(),
          currentDate: DateTime.now(),
          saveText: 'Done',
        )
        .then((result) {
          if (result != null) {
            purchaseOrder.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString()} - ${result.end.toString()}',
            );
            purchaseOrder.dateRange.value = result;
            purchaseOrder.fetchSummary();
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
        title: Text('Purchase Order Report'),
        centerTitle: true,
        actions: [
          IconButton(onPressed: show, icon: Icon(Icons.calendar_month)),
        ],
      ),
      body: Obx(
        () => purchaseOrder.loading.value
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
                                  Text('Days'),
                                  Text(
                                    '${purchaseOrder.dateRange.value.duration.inDays + 1}',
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
                                  Text('Net Purchase'),
                                  Text(
                                    'Rs. ${purchaseOrder.netOut.toStringAsFixed(2)}',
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
                                  Text('Total Items Bought'),
                                  Text(
                                    '${purchaseOrder.totalItems.toString()} (${purchaseOrder.totalQuantity.toString()})',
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
                                  Text('Total Purchase Count'),
                                  Text(
                                    purchaseOrder.purchaseOrders.length
                                        .toString(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(endIndent: 10, indent: 10),
                    Text(' Purchase Orders', style: TextStyle(fontSize: 18)),
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.only(bottom: 20),
                        itemCount: purchaseOrder.purchaseOrders.length,
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () => Get.to(
                              () => screen_purchase_order.PurchaseOrder(
                                purchaseOrder:
                                    purchaseOrder.purchaseOrders[index],
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 10,
                              children: [
                                Text(
                                  'Bill number: ${purchaseOrder.purchaseOrders[index].billNumber.value}',
                                  style: TextStyle(fontSize: 18),
                                ),
                                Text(
                                  purchaseOrder
                                      .purchaseOrders[index]
                                      .dealer
                                      .value,
                                ),
                                Text(
                                  '${purchaseOrder.purchaseOrders[index].items.length} item(s)',
                                ),
                                Text(
                                  'Net Total: Rs ${purchaseOrder.purchaseOrders[index].netTotal.value}/-',
                                ),
                              ],
                            ),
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
