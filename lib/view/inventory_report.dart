import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/view/components/image_viewer.dart';
import 'package:winery_shop/view/components/product_detail.dart';

import '../controllers/account.dart';
import '../controllers/categories.dart';
import '../controllers/dealer.dart' as controller_dealer;
import '../controllers/inventory.dart';
import '../controllers/supabase_storage.dart';
import '../misc/constants.dart';
import '../misc/custom_theme_data.dart';
import '../misc/enums.dart';
import '../misc/shared_functions.dart';
import '../models/category.dart';
import '../models/dealer.dart';
import '../models/product.dart';
import '../view/components/category_chips.dart';
import 'components/product_search_bar.dart';
import 'components/products_tile.dart';

class InventoryReport extends StatefulWidget {
  const InventoryReport({super.key});

  @override
  State<InventoryReport> createState() => _InventoryReportState();
}

class _InventoryReportState extends State<InventoryReport> {
  Inventory inventory = Get.find<Inventory>();
  Account account = Get.find<Account>();
  controller_dealer.Dealer dealers = Get.put(controller_dealer.Dealer());
  SupabaseStorage supabaseStorage = Get.find<SupabaseStorage>();
  Categories categories = Get.find<Categories>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      inventory.filterList(inventory: true);
      dealers.getDealers();
      dealers.filteredDealers.refresh();
    });
  }

  @override
  dispose() {
    super.dispose();
    Get.delete<controller_dealer.Dealer>();
    // Get.delete<SupabaseStorage>();
  }

  @override
  Widget build(BuildContext context) {
    if (account.isMobile.value) {
      return appViewReport();
    } else {
      return webViewReport();
    }
  }

  // report view for web app
  Card webViewReport() {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      margin: EdgeInsets.all(10),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  spacing: 20,
                  children: [
                    Obx(
                      () => Text(
                        'INVENTORY REPORT (${inventory.filteredList.length})',
                        style: customThemeData(context).textTheme.labelLarge!
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => productDetail(),
                  icon: Icon(CupertinoIcons.add),
                ),
              ],
            ),

            // category chips
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemBuilder: (BuildContext context, int index) {
                  Category i = categories.categories
                      .where((cat) => cat.show)
                      .toList()[index];
                  return CategoryChips(category: i, isInventory: true);
                },
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(width: 10);
                },
                itemCount: categories.categories
                    .where((cat) => cat.show)
                    .length,
              ),
            ),

            // search bar
            Row(children: [Expanded(child: ProductSearchBar())]),

            // product detail labels
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'PRODUCT NAME',
                    style: customThemeData(context).textTheme.labelSmall!
                        .copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  child: Text(
                    'CATEGORY',
                    style: customThemeData(context).textTheme.labelSmall!
                        .copyWith(fontWeight: FontWeight.w500),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (inventory.filterBy.value == Filter.mrpAsc) {
                        inventory.filterBy(Filter.mrpDesc);
                      } else {
                        inventory.filterBy(Filter.mrpAsc);
                      }
                      inventory.sortList();
                    },
                    child: Obx(
                      () => Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'MRP',
                            style: customThemeData(context)
                                .textTheme
                                .labelSmall!
                                .copyWith(fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center,
                          ),
                          if (inventory.filterBy.value == Filter.mrpAsc)
                            Icon(CupertinoIcons.down_arrow)
                          else if (inventory.filterBy.value == Filter.mrpDesc)
                            Icon(CupertinoIcons.up_arrow),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (inventory.filterBy.value == Filter.retailAsc) {
                        inventory.filterBy(Filter.retailDesc);
                      } else {
                        inventory.filterBy(Filter.retailAsc);
                      }
                      inventory.sortList();
                    },
                    child: Obx(
                      () => Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'COST',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (inventory.filterBy.value == Filter.retailAsc)
                            Icon(CupertinoIcons.down_arrow)
                          else if (inventory.filterBy.value ==
                              Filter.retailDesc)
                            Icon(CupertinoIcons.up_arrow),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (inventory.filterBy.value == Filter.stockAsc) {
                        inventory.filterBy(Filter.stockDesc);
                      } else {
                        inventory.filterBy(Filter.stockAsc);
                      }
                      inventory.sortList();
                    },
                    child: Obx(
                      () => Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'STOCK QTY',
                            style: customThemeData(
                              context,
                            ).textTheme.labelSmall,
                            textAlign: TextAlign.center,
                          ),
                          if (inventory.filterBy.value == Filter.stockAsc)
                            Icon(CupertinoIcons.down_arrow)
                          else if (inventory.filterBy.value == Filter.stockDesc)
                            Icon(CupertinoIcons.up_arrow),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 40),
              ],
            ),
            Divider(thickness: 1),

            // products table
            Expanded(
              child: Obx(
                () => (inventory.loading.value)
                    ? Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        physics: AlwaysScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: inventory.filteredList.length,
                        itemBuilder: (BuildContext context, int index) {
                          return SizedBox(
                            height: 50,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Row(
                                    spacing: 5,
                                    children: [
                                      Text(
                                        inventory.filteredList[index].name,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${inventory.filteredList[index].unitAmount.toStringAsFixed(1)} ${inventory.filteredList[index].unit}',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    inventory.filteredList[index].category,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    inventory.filteredList[index].mrp
                                        .toStringAsFixed(2),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '${inventory.filteredList[index].retailPrice}',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    spacing: 5,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        CupertinoIcons.circle_fill,
                                        color:
                                            inventory
                                                    .filteredList[index]
                                                    .stock >
                                                5
                                            ? CupertinoColors.activeGreen
                                            : CupertinoColors.systemRed,
                                        size: 12,
                                      ),
                                      Text(
                                        '${inventory.filteredList[index].stock} units',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color:
                                              inventory
                                                      .filteredList[index]
                                                      .stock >=
                                                  2
                                              ? null
                                              : CupertinoColors.systemRed,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                IconButton(
                                  onPressed: () => productDetail(
                                    product: inventory.filteredList[index],
                                  ),
                                  icon: Icon(CupertinoIcons.ellipsis),
                                ),
                              ],
                            ),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) =>
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              child: Divider(thickness: 0.3),
                            ),
                      ),
              ),
            ),
            // SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // report view for mobile app
  Card appViewReport() {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.all(5),
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          spacing: 10,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Text(
                      'INVENTORY REPORT',
                      style: customThemeData(context).textTheme.labelMedium!
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    if (account.isMobile.value) {
                      Get.to(() => ProductDetail());
                    } else {
                      productDetail();
                    }
                  },
                  icon: Icon(CupertinoIcons.add),
                ),
              ],
            ),

            // category chips
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                itemBuilder: (BuildContext context, int index) {
                  Category i = categories.categories
                      .where((cat) => cat.show)
                      .toList()[index];
                  return CategoryChips(category: i, isInventory: true);
                },
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(width: 10);
                },
                itemCount: categories.categories
                    .where((cat) => cat.show)
                    .length,
              ),
            ),

            // search bar
            Row(children: [Expanded(child: ProductSearchBar())]),

            // product list
            Expanded(
              child: Obx(
                () => ListView.builder(
                  physics: AlwaysScrollableScrollPhysics(),
                  itemCount: inventory.filteredList.length,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int index) {
                    return ProductsTile(product: inventory.filteredList[index]);
                  },
                ),
                // : SizedBox(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // product detail for web view
  productDetail({Product? product}) async {
    final formKey = GlobalKey<FormState>();
    RxBool includeVat = false.obs;

    if (product != null) {
      inventory.barcode.value.text = product.barcode;
      inventory.name.value.text = product.name;
      inventory.landingPrice.value.text = product.retailPrice.toStringAsFixed(
        2,
      );
      inventory.retailPrice.value.text =
          (double.parse(inventory.landingPrice.value.text) +
                  (0.13 * double.parse(inventory.landingPrice.value.text)))
              .toStringAsFixed(2);
      inventory.mrp.value.text = product.mrp.toStringAsFixed(2);
      inventory.unit.value.text = product.unit.toString();
      inventory.unitAmount.value.text = product.unitAmount.toStringAsFixed(1);
      inventory.bulkQty.value.text = product.unitConversion.toString();
      inventory.category.value.text = product.category;
      inventory.stock.value.text = product.stock.toString();

      debugPrint('>> item category: ${product.category}');

      inventory.dealer.value.text = dealers.filteredDealers
          .firstWhere(
            (d) => d.name.toLowerCase() == product.dealer.toLowerCase(),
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

    includeVat(product == null ? false : product.includeVat);

    return Get.defaultDialog(
      title: 'PRODUCT DETAIL',
      content: Obx(
        () => dealers.loadingDealers.value
            ? CircularProgressIndicator()
            : Center(
                child: Container(
                  padding: const EdgeInsets.all(20.0),
                  width: MediaQuery.sizeOf(context).width / 1.5,
                  child: IntrinsicHeight(
                    child: Form(
                      key: formKey,
                      child: Row(
                        spacing: 20,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(150),
                                child: CachedNetworkImage(
                                  height: 300,
                                  width: 300,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) {
                                    debugPrint(
                                      ">> error loading image: $error\n$url",
                                    );

                                    return Image.asset(logoNoBg);
                                  },
                                  imageUrl: product == null
                                      ? ''
                                      : supabaseStorage.getInventoryImage(
                                          filePathName:
                                              '${product.name.toLowerCase()}.jpg',
                                        ),
                                ),
                              ),
                              Row(
                                spacing: 100,
                                children: [
                                  if (product != null)
                                    GestureDetector(
                                      onTap: () => Get.to(
                                        () => ImageViewer(
                                          image: supabaseStorage.getInventoryImage(
                                            filePathName:
                                                '${product.name.toLowerCase()}.jpg',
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
                                  CircleAvatar(
                                    backgroundColor: customThemeData(
                                      context,
                                    ).cardColor,
                                    child: Icon(
                                      CupertinoIcons.camera_fill,
                                      color: CupertinoColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 20,
                              children: [
                                Row(
                                  spacing: 20,
                                  children: [
                                    // barcode
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: Obx(
                                          () => TextFormField(
                                            controller: inventory.barcode.value,
                                            textInputAction:
                                                TextInputAction.next,
                                            decoration: InputDecoration(
                                              hintText: '011219928',
                                              labelText: 'ITEM BARCODE',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter the barcode number or scan the barcode!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                    ),

                                    // name
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: Obx(
                                          () => TextFormField(
                                            controller: inventory.name.value,
                                            textInputAction:
                                                TextInputAction.next,
                                            decoration: InputDecoration(
                                              hintText:
                                                  'Barahsinghe Pilsner Longneck',
                                              labelText: 'ITEM NAME',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter name of the product!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                    ),

                                    // qty
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: Obx(
                                          () => TextFormField(
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                  decimal: true,
                                                  signed: false,
                                                ),
                                            controller: inventory.stock.value,
                                            textInputAction:
                                                TextInputAction.done,
                                            decoration: InputDecoration(
                                              hintText: '0, 1, 2, ...',
                                              labelText: 'STOCK COUNT',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter the stock quantity!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // landing price (cog)
                                Row(
                                  spacing: 20,
                                  children: [
                                    // cost
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: Obx(
                                          () => TextFormField(
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                  decimal: true,
                                                  signed: false,
                                                ),
                                            controller:
                                                inventory.landingPrice.value,
                                            textInputAction:
                                                TextInputAction.next,
                                            decoration: InputDecoration(
                                              hintText: '605.67',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              labelText: 'COG',
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            onFieldSubmitted: (v) {
                                              inventory.retailPrice.value.text =
                                                  (double.parse(v) +
                                                          (0.13 *
                                                              double.parse(v)))
                                                      .toStringAsFixed(2);
                                            },
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter rate for the item!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                    ),

                                    Obx(
                                      () => Row(
                                        children: [
                                          Checkbox(
                                            value: includeVat.value,
                                            onChanged: (bool? newValue) {
                                              includeVat(newValue);
                                            },
                                          ),
                                          Text('VAT'),
                                        ],
                                      ),
                                    ),

                                    // cost with VAT
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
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
                                            controller:
                                                inventory.retailPrice.value,
                                            textInputAction:
                                                TextInputAction.next,
                                            readOnly: true,
                                            decoration: InputDecoration(
                                              hintText: '605.67',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              labelText: 'COG w VAT',
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter rate for the item!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                    ),

                                    // mrp
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: Obx(
                                          () => TextFormField(
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                  decimal: true,
                                                  signed: false,
                                                ),
                                            controller: inventory.mrp.value,
                                            textInputAction:
                                                TextInputAction.next,
                                            decoration: InputDecoration(
                                              hintText: '650.00',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              labelText: 'MRP',
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter MRP for the item';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                Row(
                                  spacing: 20,
                                  children: [
                                    // category
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: Obx(
                                            () => DropdownButton(
                                              value:
                                                  inventory
                                                      .category
                                                      .value
                                                      .text
                                                      .isEmpty
                                                  ? null
                                                  : inventory
                                                        .category
                                                        .value
                                                        .text,
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 15,
                                                vertical: 7,
                                              ),
                                              isExpanded: false,
                                              hint: Text(
                                                'Select item category',
                                                style: customThemeData(context)
                                                    .textTheme
                                                    .bodyLarge!
                                                    .copyWith(
                                                      fontStyle:
                                                          FontStyle.italic,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                              ),
                                              icon: const Icon(
                                                Icons.keyboard_arrow_down,
                                              ),
                                              items: categories.categories.map((
                                                Category category,
                                              ) {
                                                return DropdownMenuItem(
                                                  value: category.name,
                                                  child: Text(
                                                    category.name,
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
                                              }).toList(),
                                              onChanged: (String? newValue) {
                                                inventory.category.value.text =
                                                    newValue!;
                                                debugPrint(
                                                  '>> selected category: ${inventory.category.value.text}',
                                                );
                                                inventory.category.refresh();
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // vendors
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: Obx(
                                            () => (dealers.loadingDealers.value)
                                                ? Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  )
                                                : DropdownButton(
                                                    value:
                                                        inventory
                                                            .dealer
                                                            .value
                                                            .text
                                                            .isEmpty
                                                        ? null
                                                        : inventory
                                                              .dealer
                                                              .value
                                                              .text,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 15,
                                                          vertical: 7,
                                                        ),
                                                    isExpanded: false,
                                                    hint: Text(
                                                      'Select vendors',
                                                      style:
                                                          customThemeData(
                                                                context,
                                                              )
                                                              .textTheme
                                                              .bodyLarge!
                                                              .copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                fontStyle:
                                                                    FontStyle
                                                                        .italic,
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
                                                          style:
                                                              customThemeData(
                                                                    context,
                                                                  )
                                                                  .textTheme
                                                                  .bodyLarge!
                                                                  .copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                        ),
                                                      );
                                                    }).toList(),
                                                    onChanged: (String? newValue) {
                                                      inventory
                                                              .dealer
                                                              .value
                                                              .text =
                                                          newValue!;
                                                      debugPrint(
                                                        '>> selected vendor: ${inventory.dealer.value.text}',
                                                      );
                                                      inventory.dealer
                                                          .refresh();
                                                    },
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                Row(
                                  spacing: 20,
                                  children: [
                                    // amount
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: Obx(
                                          () => TextFormField(
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                  decimal: true,
                                                  signed: false,
                                                ),
                                            controller:
                                                inventory.unitAmount.value,
                                            textInputAction:
                                                TextInputAction.next,
                                            onTap: () => inventory
                                                .unitAmount
                                                .value
                                                .clear(),
                                            decoration: InputDecoration(
                                              hintText: '330',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              labelText: 'Amount per unit',
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Please enter valid unit amount!';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ),
                                    ),

                                    // unit
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: Obx(
                                            () => DropdownButton(
                                              value:
                                                  inventory
                                                      .unit
                                                      .value
                                                      .text
                                                      .isEmpty
                                                  ? null
                                                  : inventory.unit.value.text,
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 15,
                                                vertical: 7,
                                              ),
                                              isExpanded: false,
                                              hint: Text(
                                                'Select unit for item',
                                                style: customThemeData(context)
                                                    .textTheme
                                                    .bodyLarge!
                                                    .copyWith(
                                                      fontStyle:
                                                          FontStyle.italic,
                                                      fontWeight:
                                                          FontWeight.w400,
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
                                                    style:
                                                        customThemeData(context)
                                                            .textTheme
                                                            .bodyLarge!
                                                            .copyWith(
                                                              fontStyle:
                                                                  FontStyle
                                                                      .normal,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: (String? newValue) {
                                                inventory.unit.value.text =
                                                    newValue!;
                                                debugPrint(
                                                  '>> selected unit: ${inventory.unit.value.text}',
                                                );
                                                inventory.unit.refresh();
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // bulk amount
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.brown,
                                          ),
                                        ),
                                        child: Obx(
                                          () => TextFormField(
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                  decimal: true,
                                                  signed: false,
                                                ),
                                            controller: inventory.bulkQty.value,
                                            textInputAction:
                                                TextInputAction.next,
                                            onTap: () =>
                                                inventory.bulkQty.value.clear(),
                                            decoration: InputDecoration(
                                              hintText: '12',
                                              hintStyle: TextStyle(
                                                fontStyle: FontStyle.italic,
                                              ),
                                              labelText: 'Bulk Qty',
                                              contentPadding: EdgeInsets.all(
                                                15,
                                              ),
                                              border: InputBorder.none,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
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
                                              onPressed: () => SharedFunctions()
                                                  .submitProduct(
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
              ),
      ),
    );
  }
}
