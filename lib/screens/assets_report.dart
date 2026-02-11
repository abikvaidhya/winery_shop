import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../controllers/assets.dart' as controller_assets;
import '../misc/time_conversion.dart';

class AssetsReport extends StatefulWidget {
  const AssetsReport({super.key, this.isFixed = false});

  final bool isFixed;

  @override
  State<AssetsReport> createState() => _AssetsReportState();
}

class _AssetsReportState extends State<AssetsReport> {
  controller_assets.Assets assets = Get.put(controller_assets.Assets());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    assets.fetchAssetsSummary(isFixed: widget.isFixed);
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
            assets.dateSelected(true);
            debugPrint(
              '>> selected date range: ${result.start.toString().split(' ')[0]} - ${result.end.toString().split(' ')[0]}',
            );
            assets.selectedDateRange.value = result;
            assets.fetchAssetsSummary(isFixed: widget.isFixed);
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
    Get.delete<controller_assets.Assets>();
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
                onTap: () => assets.fetchAssetsSummary(
                  isFixed: widget.isFixed,
                  showAll: true,
                ),
              ),
              ListTile(onTap: show, title: Text(' Pick date ')),
            ],
          ),
        ],
      ),
      body: ResponsiveBuilder(builder: (BuildContext context, SizingInformation screen) => Obx(
          () => assets.loading.value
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
                                  assets.dateSelected.value
                                      ? Expanded(
                                          child: Text(
                                            (assets.selectedDateRange.value.start
                                                    .isAtSameMomentAs(
                                                      assets
                                                          .selectedDateRange
                                                          .value
                                                          .end,
                                                    ))
                                                ? 'Summary for ${DateFormat.yMMMMd('en_US').format(assets.selectedDateRange.value.start)}'
                                                : 'Summary for ${DateFormat.yMMMMd('en_US').format(assets.selectedDateRange.value.start)} to ${DateFormat.yMMMMd('en_US').format(assets.selectedDateRange.value.end)}',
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
                                        (assets.dateSelected.value)
                                            ? '${assets.selectedDateRange.value.duration.inDays + 1}'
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
                                        'Rs. ${assets.netOut.toStringAsFixed(2)}',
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
                                      Text(assets.totalItems.toString()),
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
                                      Text(assets.expenseList.length.toString()),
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
                                itemCount: assets.expenseList.length,
                                shrinkWrap: true,
                                itemBuilder: (BuildContext context, int index) {
                                  return ListTile(
                                    title: Text(
                                      'Dealer: ${assets.expenseList[index].dealer}',
                                    ),
                                    trailing: Text(
                                      textAlign: TextAlign.center,
                                      full24To12(
                                        assets.expenseList[index].createdAt
                                            .toString(),
                                      ).replaceFirst(' ', '\n'),
                                    ),
                                    subtitle: Text(
                                      'Bill number: ${assets.expenseList[index].billNumber}\nNet Total: Rs ${assets.expenseList[index].netTotal}/-',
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
