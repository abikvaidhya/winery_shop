import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../controllers/inventory.dart';
import '../../../controllers/supabase_storage.dart';
import '../../../misc/constants.dart';
import '../../../misc/custom_theme_data.dart';
import '../../../models/category.dart';
import '../../../models/product.dart';
import '../../product_list.dart';
import 'customer_product_detail.dart';

class CustomerHomeCategoryTile extends StatelessWidget {
  CustomerHomeCategoryTile({super.key, required this.category});

  // inventory controller
  final inventoryController = Get.find<Inventory>();

  // supabase controller
  final supabaseStorage = Get.find<SupabaseStorage>();

  final RxInt itemCount = 0.obs;

  final Category category;

  final RxList<Product> catProducts = <Product>[].obs;

  @override
  Widget build(BuildContext context) {
    catProducts(
      inventoryController.productBox.values
          .where((p) => p.category == category.name)
          .toList(),
    );
    itemCount(catProducts.length > 6 ? 6 : catProducts.length);

    debugPrint('>> item category name: ${category.name}');
    debugPrint('>> category item count: ${itemCount.value}');

    return SizedBox(
      height: 200,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: 10,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // category label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                spacing: 10,
                children: [
                  SvgPicture.asset(
                    '$assetsFolder/$imageFolder/${category.name}.svg',
                    fit: BoxFit.contain,
                    height: 30,
                  ),
                  Text(
                    '${category.name.toUpperCase()} ($itemCount)',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  inventoryController.selectedCategory = category.obs;
                  Get.to(() => ProductList(productQuery: category.name));
                },
                icon: Icon(CupertinoIcons.ellipsis),
              ),
            ],
          ),

          Expanded(
            child: Obx(
              () => ListView.builder(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                itemCount: itemCount.value,
                itemBuilder: (BuildContext context, int index) {
                  return OpenContainer(
                    closedColor: Colors.transparent,
                    transitionDuration: Duration(milliseconds: 400),
                    closedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                    closedElevation: 0,
                    closedBuilder: (BuildContext context, void Function() action) => Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      margin: EdgeInsets.all(5),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                            child: CachedNetworkImage(
                              // height: 300,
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
                              imageUrl: supabaseStorage.getInventoryImage(
                                filePathName:
                                    '${catProducts[index].name.toLowerCase()}.jpg',
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(10),
                            width: 300,

                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.all(
                                Radius.circular(15),
                              ),
                              color: Colors.brown.withValues(alpha: 0.6),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 5,
                              children: [
                                Text(
                                  catProducts[index].name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: customThemeData(context)
                                      .textTheme
                                      .labelLarge!
                                      .copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: CupertinoColors.white,
                                      ),
                                ),

                                Text(
                                  '${catProducts[index].unitAmount} ${catProducts[index].unit}',
                                  // maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: customThemeData(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(
                                        fontStyle: FontStyle.italic,
                                        color: CupertinoColors.white,
                                      ),
                                ),
                                Text(
                                  'Rs. ${catProducts[index].mrp.toStringAsFixed(1)}',
                                  style: customThemeData(context)
                                      .textTheme
                                      .labelSmall!
                                      .copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: CupertinoColors.white,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    onClosed: (val) {
                      // inventory.searchController.value.clear();
                      // inventory.filteredList.clear();
                    },
                    openBuilder:
                        (
                          BuildContext context,
                          void Function({Object? returnValue}) action,
                        ) {
                          // inventory.selectedCategory = widget.category.obs;
                          return CustomerProductDetail(
                            product: catProducts[index],
                          );
                          // return ProductList(productQuery: widget.category.name);
                        },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
    // return OpenContainer(
    //   transitionDuration: Duration(milliseconds: 400),
    //   closedShape: RoundedRectangleBorder(
    //     borderRadius: BorderRadius.all(Radius.circular(15)),
    //   ),
    //   closedElevation: 5,
    //   closedBuilder: (BuildContext context, void Function() action) => SizedBox(
    //     child: Stack(
    //       alignment: Alignment.center,
    //       children: [
    //         SvgPicture.asset(
    //           '$assetsFolder/$imageFolder/${widget.category.name}.svg',
    //           fit: BoxFit.cover,
    //         ),
    //         Container(
    //           decoration: BoxDecoration(
    //             color: Colors.black54,
    //             borderRadius: BorderRadius.all(Radius.circular(15)),
    //           ),
    //           child: Center(
    //             child: Text(
    //               widget.category.name.toUpperCase(),
    //               style: TextStyle(color: Colors.white),
    //               textAlign: TextAlign.center,
    //             ),
    //           ),
    //         ),
    //       ],
    //     ),
    //   ),
    //   onClosed: (val) {
    //     inventory.searchController.value.clear();
    //     inventory.filteredList.clear();
    //   },
    //   openBuilder:
    //       (BuildContext context, void Function({Object? returnValue}) action) {
    //         inventory.selectedCategory = widget.category.obs;
    //         return ProductList(productQuery: widget.category.name);
    //       },
    // );
  }
}
