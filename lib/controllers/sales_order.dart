import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SalesOrder extends GetxController {
  Rx<DateTimeRange?> selectedDateRange = DateTimeRange(
    start: DateTime(2025, 9, 25),
    end: DateTime.now(),
  ).obs;
}
