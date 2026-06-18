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
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: (barcode) {
                if (barcode.barcodes.isNotEmpty &&
                    barcode.barcodes.first.rawValue != null) {
                  inventory.barcodeScan(barcode.barcodes.first.rawValue);
                }
                debugPrint(
                  '>> barcode scanned: ${inventory.barcodeScan.value}',
                );
                Get.back();
              },
            ),
          ),
        ],
      ),
    );
  }
}
