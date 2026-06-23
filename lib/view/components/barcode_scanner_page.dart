import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../controllers/inventory.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  Inventory inventory = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      onDetect: (barcode) {
        debugPrint('>> barcode scanned: ${barcode.barcodes.first.rawValue}');
        if (barcode.barcodes.isNotEmpty &&
            barcode.barcodes.first.rawValue != null &&
            inventory.barcodeScan.value.isEmpty) {
          inventory.barcodeScan(barcode.barcodes.first.rawValue);
          Get.back();
          return;
        }
      },
    );
  }
}
