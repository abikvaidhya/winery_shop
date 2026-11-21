import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:winery_shop/misc/shared_functions.dart';

import '../../controllers/categories.dart';
import '../../controllers/dealer.dart' as controller_dealer;
import '../../controllers/inventory.dart';
import '../../controllers/supabase_storage.dart';
import '../../misc/constants.dart';
import '../../misc/custom_theme_data.dart';
import '../../models/category.dart';
import '../../models/dealer.dart';
import '../../models/product.dart';
import 'barcode_scanner_page.dart';
import 'image_viewer.dart';

class ProductDetail extends StatelessWidget {
  ProductDetail({super.key, this.product});

  // form key
  final formKey = GlobalKey<FormState>();

  final Product? product;

  // inventory controller
  final Inventory inventoryController = Get.find<Inventory>();

  // dealers controller
  final controller_dealer.Dealer dealersController =
      Get.find<controller_dealer.Dealer>();

  // categories controller
  final Categories categoriesController = Get.find<Categories>();

  // supabase controller
  final SupabaseStorage supabaseStorage = Get.find<SupabaseStorage>();

  final RxBool includeVat = false.obs;

  final Rx<ImagePicker> imagePicker = ImagePicker().obs;

  // image picker/camera selection
  _showPicker({required BuildContext context}) async {
    debugPrint('>> opening selection dialogue pop-up');
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Library'),
                onTap: () {
                  getImage(context, ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  getImage(context, ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // get process picked/captured image
  Future getImage(BuildContext context, ImageSource img) async {
    final pickedFile = await imagePicker.value.pickImage(source: img);

    XFile? xfilePick = pickedFile;

    if (xfilePick != null) {
      final foundation.Uint8List bytes = await xfilePick.readAsBytes();
      try {
        SupabaseStorage().uploadInventoryImage(
          filePathName:
              '${inventoryController.name.value.text.toLowerCase()}.jpg',
          imageBytes: bytes,
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Photo saved')));
        return File(pickedFile!.path).obs;
      } catch (e) {
        debugPrint('>> error uploading photo to storage: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not upload image at the moment!'),
          ),
        );
        rethrow;
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image to save!')),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Rx<File?> image = null.obs;
    if (product != null) {
      inventoryController.barcode.value.text = product!.barcode;
      inventoryController.name.value.text = product!.name;
      inventoryController.landingPrice.value.text = product!.retailPrice
          .toStringAsFixed(2);
      inventoryController.retailPrice.value.text =
          (double.parse(inventoryController.landingPrice.value.text) +
                  (0.13 *
                      double.parse(
                        inventoryController.landingPrice.value.text,
                      )))
              .toStringAsFixed(2);
      inventoryController.mrp.value.text = product!.mrp.toStringAsFixed(2);
      inventoryController.unit.value.text = product!.unit.toString();
      inventoryController.unitAmount.value.text = product!.unitAmount
          .toStringAsFixed(1);
      inventoryController.bulkQty.value.text = product!.unitConversion
          .toString();
      inventoryController.category.value.text = product!.category;
      inventoryController.stock.value.text = product!.stock.toString();

      debugPrint('>> item category: ${product!.category}');
      // dealers.getDealers();
      inventoryController.dealer.value.text = dealersController.filteredDealers
          .firstWhere(
            (d) => d.name.toLowerCase() == product!.dealer.toLowerCase(),
          )
          .name;
    } else {
      inventoryController.barcode.value.clear();
      inventoryController.name.value.clear();
      inventoryController.landingPrice.value.clear();
      inventoryController.retailPrice.value.clear();
      inventoryController.mrp.value.clear();
      inventoryController.unit.value.text = 'ml';
      inventoryController.unitAmount.value.clear();
      inventoryController.bulkQty.value.text = '0';
      inventoryController.category.value.clear();
      inventoryController.stock.value.text = '0';
    }

    includeVat(product == null ? false : product!.includeVat);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          product == null ? 'New Product' : product!.name,
          style: customThemeData(context).textTheme.labelMedium!.copyWith(
            fontWeight: FontWeight.w600,
            color: CupertinoColors.white,
          ),
        ),
      ),
      body: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.all(5),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Obx(
            () => dealersController.loadingDealers.value
                ? CircularProgressIndicator()
                : ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      // product image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(150),
                        child: CachedNetworkImage(
                          height: 300,
                          width: 300,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) {
                            debugPrint(">> error loading image: $error\n$url");

                            return Image.asset(logoNoBg);
                          },
                          imageUrl: product == null
                              ? ''
                              : supabaseStorage.getInventoryImage(
                                  filePathName:
                                      '${product!.name.toLowerCase()}.jpg',
                                ),
                        ),
                      ),

                      // image section
                      if (product != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              GestureDetector(
                                onTap: () => Get.to(
                                  () => ImageViewer(
                                    image: supabaseStorage.getInventoryImage(
                                      filePathName:
                                          '${product!.name.toLowerCase()}.jpg',
                                    ),
                                  ),
                                ),
                                child: CircleAvatar(
                                  backgroundColor: customThemeData(
                                    context,
                                  ).cardColor,
                                  child: Icon(
                                    CupertinoIcons.eye_fill,
                                    color: CupertinoColors.white,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(CupertinoIcons.camera),
                                onPressed: () => _showPicker(context: context),
                              ),
                              GestureDetector(
                                onTap: () {
                                  debugPrint(
                                    '>> opening selection dialogue pop-up',
                                  );

                                  _showPicker(context: context);
                                },
                                child: CircleAvatar(
                                  backgroundColor: customThemeData(
                                    context,
                                  ).cardColor,
                                  child: Icon(
                                    CupertinoIcons.camera_fill,
                                    color: CupertinoColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // product detail form
                      Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 20,
                          children: [
                            // item barcode
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: Obx(
                                () => TextFormField(
                                  controller: inventoryController.barcode.value,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    suffix: IconButton(
                                      onPressed: () {
                                        inventoryController.barcodeScan('');

                                        Get.to(
                                          () => BarcodeScannerPage(),
                                        )!.whenComplete(() {
                                          if (inventoryController
                                              .barcodeScan
                                              .value
                                              .isNotEmpty) {
                                            inventoryController
                                                .barcode
                                                .value
                                                .text = inventoryController
                                                .barcodeScan
                                                .value;
                                          }
                                        });
                                      },
                                      icon: Icon(CupertinoIcons.barcode),
                                    ),
                                    hintText: '011219928',
                                    labelText: 'ITEM BARCODE',
                                    hintStyle: TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                                    contentPadding: EdgeInsets.all(10),
                                    border: InputBorder.none,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter the barcode number or scan the barcode!';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),

                            // name
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: Obx(
                                () => TextFormField(
                                  controller: inventoryController.name.value,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    hintText: 'Barahsinghe Pilsner Longneck',
                                    labelText: 'ITEM NAME',
                                    hintStyle: TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                                    contentPadding: EdgeInsets.all(10),
                                    border: InputBorder.none,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter name of the product!';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),

                            // COGs
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: Obx(
                                () => TextFormField(
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: false,
                                  ),
                                  controller:
                                      inventoryController.landingPrice.value,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    hintText: '605.67',
                                    hintStyle: TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                                    labelText: 'COG',
                                    contentPadding: EdgeInsets.all(10),
                                    border: InputBorder.none,
                                  ),
                                  onFieldSubmitted: (v) {
                                    inventoryController.retailPrice.value.text =
                                        (double.parse(v) +
                                                (0.13 * double.parse(v)))
                                            .toStringAsFixed(2);
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter rate for the item!';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Obx(
                                  () => Checkbox(
                                    value: includeVat.value,
                                    onChanged: (bool? newValue) {
                                      includeVat(newValue);
                                    },
                                  ),
                                ),

                                // COG w Vat
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        enabled: includeVat.value,
                                        onTap: () {
                                          inventoryController
                                                  .retailPrice
                                                  .value
                                                  .text =
                                              (double.parse(
                                                        inventoryController
                                                            .landingPrice
                                                            .value
                                                            .text,
                                                      ) +
                                                      (0.13 *
                                                          double.parse(
                                                            inventoryController
                                                                .landingPrice
                                                                .value
                                                                .text,
                                                          )))
                                                  .toStringAsFixed(2);
                                        },
                                        keyboardType:
                                            TextInputType.numberWithOptions(
                                              decimal: true,
                                              signed: false,
                                            ),
                                        controller: inventoryController
                                            .retailPrice
                                            .value,
                                        textInputAction: TextInputAction.next,
                                        readOnly: true,
                                        decoration: InputDecoration(
                                          hintText: '605.67',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          labelText: 'COG w VAT',
                                          contentPadding: EdgeInsets.all(10),
                                          border: InputBorder.none,
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter rate for the item!';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // mrp
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: Obx(
                                () => TextFormField(
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: true,
                                    signed: false,
                                  ),
                                  controller: inventoryController.mrp.value,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    hintText: '650.00',
                                    hintStyle: TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                                    labelText: 'MRP',
                                    contentPadding: EdgeInsets.all(10),
                                    border: InputBorder.none,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter MRP for the item';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),

                            // category
                            Container(
                              width: double.maxFinite,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: Obx(
                                  () => DropdownButton(
                                    value:
                                        inventoryController
                                            .category
                                            .value
                                            .text
                                            .isEmpty
                                        ? null
                                        : inventoryController
                                              .category
                                              .value
                                              .text,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    isExpanded: false,
                                    hint: Text(
                                      'Select category',
                                      style: customThemeData(context)
                                          .textTheme
                                          .bodyLarge!
                                          .copyWith(
                                            fontStyle: FontStyle.italic,
                                            fontWeight: FontWeight.w400,
                                          ),
                                    ),
                                    icon: const Icon(Icons.keyboard_arrow_down),
                                    items: categoriesController.categories.map((
                                      Category category,
                                    ) {
                                      return DropdownMenuItem(
                                        value: category.name,
                                        child: Text(
                                          category.name,
                                          style: customThemeData(context)
                                              .textTheme
                                              .bodyLarge!
                                              .copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (String? newValue) {
                                      inventoryController.category.value.text =
                                          newValue!;
                                      debugPrint(
                                        '>> selected category: ${inventoryController.category.value.text}',
                                      );
                                      inventoryController.category.refresh();
                                    },
                                  ),
                                ),
                              ),
                            ),

                            // vendor
                            Container(
                              width: double.maxFinite,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.brown),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: Obx(
                                  () => (dealersController.loadingDealers.value)
                                      ? Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : DropdownButton(
                                          value:
                                              inventoryController
                                                  .dealer
                                                  .value
                                                  .text
                                                  .isEmpty
                                              ? null
                                              : inventoryController
                                                    .dealer
                                                    .value
                                                    .text,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          isExpanded: false,
                                          hint: Text(
                                            'Select vendors',
                                            style: customThemeData(context)
                                                .textTheme
                                                .bodyLarge!
                                                .copyWith(
                                                  fontWeight: FontWeight.w400,
                                                  fontStyle: FontStyle.italic,
                                                ),
                                          ),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_down,
                                          ),
                                          items: dealersController
                                              .filteredDealers
                                              .map((Dealer dealer) {
                                                return DropdownMenuItem(
                                                  value: dealer.name,
                                                  child: Text(
                                                    dealer.name,
                                                    style:
                                                        customThemeData(context)
                                                            .textTheme
                                                            .bodyLarge!
                                                            .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                  ),
                                                );
                                              })
                                              .toList(),
                                          onChanged: (String? newValue) {
                                            inventoryController
                                                    .dealer
                                                    .value
                                                    .text =
                                                newValue!;
                                            debugPrint(
                                              '>> selected vendor: ${inventoryController.dealer.value.text}',
                                            );
                                            inventoryController.dealer
                                                .refresh();
                                          },
                                        ),
                                ),
                              ),
                            ),

                            Row(
                              spacing: 10,
                              children: [
                                // amount
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        keyboardType:
                                            TextInputType.numberWithOptions(
                                              decimal: true,
                                              signed: false,
                                            ),
                                        controller: inventoryController
                                            .unitAmount
                                            .value,
                                        textInputAction: TextInputAction.next,
                                        onTap: () => inventoryController
                                            .unitAmount
                                            .value
                                            .clear(),
                                        decoration: InputDecoration(
                                          hintText: '330',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          labelText: 'Amount per unit',
                                          contentPadding: EdgeInsets.all(10),
                                          border: InputBorder.none,
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter valid unit amount!';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                ),

                                // unit
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.brown),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: Obx(
                                      () => DropdownButton(
                                        value:
                                            inventoryController
                                                .unit
                                                .value
                                                .text
                                                .isEmpty
                                            ? null
                                            : inventoryController
                                                  .unit
                                                  .value
                                                  .text,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 10,
                                        ),
                                        isExpanded: false,
                                        hint: Text(
                                          'Select unit for item',
                                          style: customThemeData(context)
                                              .textTheme
                                              .bodyLarge!
                                              .copyWith(
                                                fontStyle: FontStyle.italic,
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ),
                                        icon: const Icon(
                                          Icons.keyboard_arrow_down,
                                        ),
                                        items: inventoryController.units.map((
                                          String unit,
                                        ) {
                                          return DropdownMenuItem(
                                            value: unit,
                                            child: Text(
                                              unit,
                                              style: customThemeData(context)
                                                  .textTheme
                                                  .bodyLarge!
                                                  .copyWith(
                                                    fontStyle: FontStyle.normal,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (String? newValue) {
                                          inventoryController.unit.value.text =
                                              newValue!;
                                          debugPrint(
                                            '>> selected unit: ${inventoryController.unit.value.text}',
                                          );
                                          inventoryController.unit.refresh();
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            Row(
                              spacing: 10,
                              children: [
                                // stock count
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        onTap: inventoryController
                                            .stock
                                            .value
                                            .clear,
                                        keyboardType:
                                            TextInputType.numberWithOptions(
                                              decimal: true,
                                              signed: false,
                                            ),
                                        controller:
                                            inventoryController.stock.value,
                                        textInputAction: TextInputAction.done,
                                        decoration: InputDecoration(
                                          hintText: '0, 1, 2, ...',
                                          labelText: 'STOCK COUNT',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          contentPadding: EdgeInsets.all(10),
                                          border: InputBorder.none,
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter the stock quantity!';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                ),

                                // bulk qty
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.brown),
                                    ),
                                    child: Obx(
                                      () => TextFormField(
                                        keyboardType:
                                            TextInputType.numberWithOptions(
                                              decimal: true,
                                              signed: false,
                                            ),
                                        controller:
                                            inventoryController.bulkQty.value,
                                        textInputAction: TextInputAction.next,
                                        onTap: inventoryController
                                            .bulkQty
                                            .value
                                            .clear,
                                        decoration: InputDecoration(
                                          hintText: '12',
                                          hintStyle: TextStyle(
                                            fontStyle: FontStyle.italic,
                                          ),
                                          labelText: 'Bulk Qty',
                                          contentPadding: EdgeInsets.all(10),
                                          border: InputBorder.none,
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter valid bulk amount!';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // action buttons
                            Obx(
                              () => Row(
                                spacing: 30,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: (inventoryController.processing.value)
                                    ? [CircularProgressIndicator()]
                                    : [
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            padding: EdgeInsets.symmetric(
                                              vertical: 15,
                                              horizontal: 30,
                                            ),
                                          ),
                                          onPressed: () {
                                            inventoryController.clearFields();
                                            Get.back();
                                          },
                                          child: Text(
                                            'Cancel',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                            ),
                                          ),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.brown,
                                            padding: EdgeInsets.symmetric(
                                              vertical: 15,
                                              horizontal: 30,
                                            ),
                                          ),
                                          onPressed: () =>
                                              SharedFunctions().submitProduct(
                                                product: product,
                                                vat: includeVat.value,
                                                context: context,
                                              ),
                                          child: Text(
                                            (product == null)
                                                ? 'Save'
                                                : 'Update',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                            ),
                                          ),
                                        ),
                                      ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
