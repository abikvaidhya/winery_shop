import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/supabase_storage.dart';

class PopUpComponents {
  SupabaseStorage supbaseStorage = Get.put(
    SupabaseStorage(),
  ); // storage controller

  showQR() async {
    // String imageUrl = await supbaseStorage.getStoreImage(
    //   filePathName: 'qr.jpg',
    // );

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
                CachedNetworkImage(
                  imageUrl: await supbaseStorage.getStoreImage(
                    filePathName: 'qr.jpg',
                  ),
                  height: 400,
                  fit: BoxFit.cover,
                ),
                // Image.network(imageUrl, height: 400, fit: BoxFit.cover),
                Text('QR'),
              ],
            ),
            Column(
              children: [
                CachedNetworkImage(
                  imageUrl: await supbaseStorage.getStoreImage(
                    filePathName: 'pod_qr.jpg',
                  ),
                  height: 400,
                  fit: BoxFit.cover,
                ),
                // Image.asset(podQr, height: 400, fit: BoxFit.cover),
                Text('PODs QR'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
