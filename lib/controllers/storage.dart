import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../misc/constants.dart';
import '../misc/dependencies.dart';

class SupabaseStorage extends GetxController {
  SB sb = SB.instance; // supabase instance
  RxBool processing = false.obs;

  // get store related image
  Future<String> getStoreImage({required String filePathName}) async {
    try {
      String imageUrl = sb.supabase.client.storage
          .from(sbStoreImages)
          .getPublicUrl(filePathName);
      debugPrint('>> return image path: $imageUrl');
      return imageUrl;
    } catch (e) {
      debugPrint('>> error retrieving store image path: $e');
      rethrow;
    }
  }

  // upload store related image
  uploadStoreImage({required String filePathName, required imageBytes}) async {
    await sb.supabase.client.storage
        .from(sbStoreImages)
        .uploadBinary(
          filePathName,
          imageBytes,
          fileOptions: FileOptions(upsert: true),
        )
        .then((c) => c)
        .catchError((e) {
          debugPrint('>> error uploading store image: $e');
          throw e;
        });
  }

  // get inventory related image
  String getInventoryImage({required String filePathName}) {
    return sb.supabase.client.storage
        .from(sbInventoryImages)
        .getPublicUrl(filePathName);
  }

  // upload inventory related image
  uploadInventoryImage({
    required String filePathName,
    required imageBytes,
  }) async {
    await sb.supabase.client.storage
        .from(sbInventoryImages)
        .uploadBinary(
          filePathName,
          imageBytes,
          fileOptions: FileOptions(upsert: true),
        )
        .then((c) => c)
        .catchError((e) {
          debugPrint('>> error uploading inventory image: $e');
          throw e;
        });
  }
}
