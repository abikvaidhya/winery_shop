import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../controllers/assets.dart' as controller_assets;
import '../misc/time_conversion.dart';

class AssetsReport extends StatelessWidget {
   AssetsReport({super.key, this.isFixed = false});

  final bool isFixed;

  final controller_assets.Assets assetsController = Get.put(controller_assets.Assets());

  show(BuildContext context) async {
    await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025, 9, 01),
          lastDate: DateTime.now(),
          currentDate: DateTime.now(),
          saveText: 'Done',
        )
        .then((result) {
          if (result != null) {
            assetsController.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString().split(' ')[0]} - ${result.end.toString().split(' ')[0]}',
            );
            assetsController.selectedDateRange.value = result;
            assetsController.fetchAssetsSummary(isFixed: isFixed);
          }
        })
        .catchError((e) {
          debugPrint('>> error picking date: ${e.toString()}');
        });
  }

  @override
  Widget build(BuildContext context) {
    assetsController.fetchAssetsSummary(isFixed: isFixed);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          (isFixed) ? 'Fixed Assets Report' : 'Current Assets Report',
        ),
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
                onTap: () => assetsController.fetchAssetsSummary(
                  isFixed: isFixed,
                  showAll: true,
                ),
              ),
              ListTile(onTap: ()=>show(context), title: Text(' Pick date ')),
            ],
          ),
        ],
      ),
      body: ResponsiveBuilder(builder: (BuildContext context, SizingInformation screen) => Obx(
          () => assetsController.loading.value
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
                                  assetsController.dateSelected.value
                                      ? Expanded(
                                          child: Text(
                                            (assetsController.selectedDateRange.value.start
                                                    .isAtSameMomentAs(
                                                      assetsController
                                                          .selectedDateRange
                                                          .value
                                                          .end,
                                                    ))
                                                ? 'Summary for ${DateFormat.yMMMMd('en_US').format(assetsController.selectedDateRange.value.start)}'
                                                : 'Summary for ${DateFormat.yMMMMd('en_US').format(assetsController.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(assetsController.selectedDateRange.value.end)}',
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
                                        (assetsController.dateSelected.value)
                                            ? '${assetsController.selectedDateRange.value.duration.inDays + 1}'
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
                                        'Rs. ${assetsController.netOut.toStringAsFixed(2)}',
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
                                      Text(assetsController.totalItems.toString()),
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
                                      Text(assetsController.expenseList.length.toString()),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Divider(endIndent: 10, indent: 10),
                          ],
                        ),

                        // summary
                        if (screen.isDesktop || screen.isLarge || screen.isTablet)
                          Column(
                            spacing: 10,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Assets', style: TextStyle(fontSize: 18)),
                              ListView.separated(
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: assetsController.expenseList.length,
                                shrinkWrap: true,
                                itemBuilder: (BuildContext context, int index) {
                                  return ListTile(
                                    title: Text(
                                      'Dealer: ${assetsController.expenseList[index].dealer}',
                                    ),
                                    trailing: Text(
                                      textAlign: TextAlign.center,
                                      full24To12(
                                        assetsController.expenseList[index].createdAt
                                            .toString(),
                                      ).replaceFirst(' ', '\n'),
                                    ),
                                    subtitle: Text(
                                      'Bill number: ${assetsController.expenseList[index].billNumber}\nNet Total: Rs ${assetsController.expenseList[index].netTotal}/-',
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
