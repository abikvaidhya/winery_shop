import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:winery_shop/misc/constants.dart';

class Qr {
  showQR() {
    Get.defaultDialog(
      title: "",
      textCancel: "Back",
      barrierDismissible: true,
      radius: 15,

      content: SizedBox(
        height: 450,
        width: 450,
        child: PageView(
          children: [
            Column(
              children: [
                Image.asset(qr, height: 400, fit: BoxFit.cover),
                Text('QR'),
              ],
            ),
            Column(
              children: [
                Image.asset(podQr, height: 400, fit: BoxFit.cover),
                Text('PODs QR'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
