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

class ProductDetail extends StatefulWidget {
  const ProductDetail({super.key, this.product});

  final Product? product;

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  Inventory inventory = Get.find<Inventory>();
  controller_dealer.Dealer dealers = Get.find<controller_dealer.Dealer>();
  Categories categories = Get.find<Categories>();
  SupabaseStorage supabaseStorage = Get.find<SupabaseStorage>();
  final formKey = GlobalKey<FormState>();
  RxBool includeVat = false.obs;
  Rx<ImagePicker> imagePicker = ImagePicker().obs;
  Rx<File?> image = null.obs;

  @override
  initState() {
    super.initState();
    image(null); // initialize image file
    if (widget.product != null) {
      inventory.barcode.value.text = widget.product!.barcode;
      inventory.name.value.text = widget.product!.name;
      inventory.landingPrice.value.text = widget.product!.retailPrice
          .toStringAsFixed(2);
      inventory.retailPrice.value.text =
          (double.parse(inventory.landingPrice.value.text) +
                  (0.13 * double.parse(inventory.landingPrice.value.text)))
              .toStringAsFixed(2);
      inventory.mrp.value.text = widget.product!.mrp.toStringAsFixed(2);
      inventory.unit.value.text = widget.product!.unit.toString();
      inventory.unitAmount.value.text = widget.product!.unitAmount
          .toStringAsFixed(1);
      inventory.bulkQty.value.text = widget.product!.unitConversion.toString();
      inventory.category.value.text = widget.product!.category;
      inventory.stock.value.text = widget.product!.stock.toString();

      debugPrint('>> item category: ${widget.product!.category}');
      // dealers.getDealers();
      inventory.dealer.value.text = dealers.filteredDealers
          .firstWhere(
            (d) => d.name.toLowerCase() == widget.product!.dealer.toLowerCase(),
          )
          .name;
    } else {
      inventory.barcode.value.clear();
      inventory.name.value.clear();
      inventory.landingPrice.value.clear();
      inventory.retailPrice.value.clear();
      inventory.mrp.value.clear();
      inventory.unit.value.text = 'ml';
      inventory.unitAmount.value.clear();
      inventory.bulkQty.value.text = '0';
      inventory.category.value.clear();
      inventory.stock.value.text = '0';
    }

    includeVat(widget.product == null ? false : widget.product!.includeVat);
  }

  // image picker/camera selection
  void _showPicker({required BuildContext context}) {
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
                  getImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  getImage(ImageSource.camera);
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
  Future getImage(ImageSource img) async {
    final pickedFile = await imagePicker.value.pickImage(source: img);

    XFile? xfilePick = pickedFile;

    if (xfilePick != null) {
      final foundation.Uint8List bytes = await xfilePick.readAsBytes();
      image = File(pickedFile!.path).obs;
      try {
        SupabaseStorage().uploadInventoryImage(
          filePathName: '${inventory.name.value.text.toLowerCase()}.jpg',
          imageBytes: bytes,
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Photo saved')));
      } catch (e) {
        debugPrint('>> error uploading photo to storage: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not upload image at the moment!'),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image to save!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'New Product' : widget.product!.name,
          style: CustomThemeData.appThemeData.textTheme.labelMedium!.copyWith(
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
            () => dealers.loadingDealers.value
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
                          imageUrl: widget.product == null
                              ? ''
                              : supabaseStorage.getInventoryImage(
                                  filePathName:
                                      '${widget.product!.name.toLowerCase()}.jpg',
                                ),
                        ),
                      ),

                      // image section
                      if (widget.product != null)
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
                                          '${widget.product!.name.toLowerCase()}.jpg',
                                    ),
                                  ),
                                ),
                                child: CircleAvatar(
                                  backgroundColor:
                                      CustomThemeData.appThemeData.cardColor,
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
                                  backgroundColor:
                                      CustomThemeData.appThemeData.cardColor,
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
                                  controller: inventory.barcode.value,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    suffix: IconButton(
                                      onPressed: () {
                                        inventory.barcodeScan('');

                                        Get.to(
                                          () => BarcodeScannerPage(),
                                        )!.whenComplete(() {
                                          if (inventory
                                              .barcodeScan
                                              .value
                                              .isNotEmpty) {
                                            inventory.barcode.value.text =
                                                inventory.barcodeScan.value;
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
                                  controller: inventory.name.value,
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
                                  controller: inventory.landingPrice.value,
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
                                    inventory.retailPrice.value.text =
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
                                          inventory.retailPrice.value.text =
                                              (double.parse(
                                                        inventory
                                                            .landingPrice
                                                            .value
                                                            .text,
                                                      ) +
                                                      (0.13 *
                                                          double.parse(
                                                            inventory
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
                                        controller: inventory.retailPrice.value,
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
                                  controller: inventory.mrp.value,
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
                                    value: inventory.category.value.text.isEmpty
                                        ? null
                                        : inventory.category.value.text,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    isExpanded: false,
                                    hint: Text(
                                      'Select category',
                                      style: CustomThemeData
                                          .appThemeData
                                          .textTheme
                                          .bodyLarge!
                                          .copyWith(
                                            fontStyle: FontStyle.italic,
                                            fontWeight: FontWeight.w400,
                                          ),
                                    ),
                                    icon: const Icon(Icons.keyboard_arrow_down),
                                    items: categories.categories.map((
                                      Category category,
                                    ) {
                                      return DropdownMenuItem(
                                        value: category.name,
                                        child: Text(
                                          category.name,
                                          style: CustomThemeData
                                              .appThemeData
                                              .textTheme
                                              .bodyLarge!
                                              .copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (String? newValue) {
                                      inventory.category.value.text = newValue!;
                                      debugPrint(
                                        '>> selected category: ${inventory.category.value.text}',
                                      );
                                      inventory.category.refresh();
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
                                  () => (dealers.loadingDealers.value)
                                      ? Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : DropdownButton(
                                          value:
                                              inventory
                                                  .dealer
                                                  .value
                                                  .text
                                                  .isEmpty
                                              ? null
                                              : inventory.dealer.value.text,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          isExpanded: false,
                                          hint: Text(
                                            'Select vendors',
                                            style: CustomThemeData
                                                .appThemeData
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
                                          items: dealers.filteredDealers.map((
                                            Dealer dealer,
                                          ) {
                                            return DropdownMenuItem(
                                              value: dealer.name,
                                              child: Text(
                                                dealer.name,
                                                style: CustomThemeData
                                                    .appThemeData
                                                    .textTheme
                                                    .bodyLarge!
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (String? newValue) {
                                            inventory.dealer.value.text =
                                                newValue!;
                                            debugPrint(
                                              '>> selected vendor: ${inventory.dealer.value.text}',
                                            );
                                            inventory.dealer.refresh();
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
                                        controller: inventory.unitAmount.value,
                                        textInputAction: TextInputAction.next,
                                        onTap: () =>
                                            inventory.unitAmount.value.clear(),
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
                                        value: inventory.unit.value.text.isEmpty
                                            ? null
                                            : inventory.unit.value.text,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 10,
                                        ),
                                        isExpanded: false,
                                        hint: Text(
                                          'Select unit for item',
                                          style: CustomThemeData
                                              .appThemeData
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
                                        items: inventory.units.map((
                                          String unit,
                                        ) {
                                          return DropdownMenuItem(
                                            value: unit,
                                            child: Text(
                                              unit,
                                              style: CustomThemeData
                                                  .appThemeData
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
                                          inventory.unit.value.text = newValue!;
                                          debugPrint(
                                            '>> selected unit: ${inventory.unit.value.text}',
                                          );
                                          inventory.unit.refresh();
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
                                        onTap: inventory.stock.value.clear,
                                        keyboardType:
                                            TextInputType.numberWithOptions(
                                              decimal: true,
                                              signed: false,
                                            ),
                                        controller: inventory.stock.value,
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
                                        controller: inventory.bulkQty.value,
                                        textInputAction: TextInputAction.next,
                                        onTap: inventory.bulkQty.value.clear,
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
                                children: (inventory.processing.value)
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
                                            inventory.clearFields();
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
                                                product: widget.product,
                                                vat: includeVat.value,
                                                context: context,
                                              ),
                                          child: Text(
                                            (widget.product == null)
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
