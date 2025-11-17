import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/constants.dart';

class Qr {
  showQR() {
    Get.defaultDialog(
      title: "QRs",
      textCancel: "Back",
      barrierDismissible: true,
      radius: 15,

      content: SizedBox(
        height: 350,
        width: 400,
        child: PageView(
          children: [
            Column(
              children: [
                Image.asset(qr, height: 325, fit: BoxFit.cover),
                Text('QR'),
              ],
            ),
            Column(
              children: [
                Image.asset(podQr, height: 325, fit: BoxFit.cover),
                Text('PODs QR'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
