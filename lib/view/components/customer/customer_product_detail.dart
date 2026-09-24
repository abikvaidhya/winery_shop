import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/account.dart';
import '../../../controllers/supabase_storage.dart';
import '../../../misc/constants.dart';
import '../../../misc/custom_theme_data.dart';
import '../../../models/product.dart';

class CustomerProductDetail extends StatelessWidget {
  CustomerProductDetail({super.key, required this.product});

  // product model
  final Product product;

  // account controller
  final Account accountController = Get.find<Account>();

  // supabase storage controller
  final SupabaseStorage supabaseStorage = Get.find<SupabaseStorage>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: accountController.isMobile.value
          ? AppBar(
              title: Text(
                product.name,
                style: customThemeData(context).textTheme.labelMedium!
                    .copyWith(
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
              ),
            )
          : null,
      backgroundColor: Colors.brown.shade100,
      body: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        margin: EdgeInsets.all(10),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            spacing: 20,
            children: [
              if (!accountController.isMobile.value)
                Row(
                  spacing: 10,
                  children: [
                    IconButton(
                      onPressed: Get.back,
                      icon: Icon(CupertinoIcons.back),
                    ),
                    Expanded(
                      child: Text(
                        product.name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 20,
                children: [
                  CachedNetworkImage(
                    height: 700,
                    width: 500,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        const CircularProgressIndicator(),
                    errorWidget: (context, url, error) {
                      debugPrint(">> error loading image: $error\n$url");

                      return Image.asset(logoNoBg);
                    },
                    imageUrl: supabaseStorage.getInventoryImage(
                      filePathName: '${product.name.toLowerCase()}.jpg',
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 20,
                    children: [
                      Text(
                        product.name,
                        style: customThemeData(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(
                              fontWeight: FontWeight.w600,
                              // color: CupertinoColors.white,
                            ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Text(
                            'Category:',
                            style: customThemeData(context)
                                .textTheme
                                .labelMedium!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                          Text(
                            product.category,
                            style: customThemeData(context)
                                .textTheme
                                .labelSmall!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                        ],
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Text(
                            'Amount:',
                            style: customThemeData(context)
                                .textTheme
                                .labelMedium!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                          Text(
                            '${product.unitAmount} ${product.unit}',
                            style: customThemeData(context)
                                .textTheme
                                .labelSmall!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                        ],
                      ),

                      Text(
                        product.stock < 3
                            ? product.stock < 1
                                  ? 'Out of Stock'
                                  : 'Low stock'
                            : '${product.stock.toInt()} left',
                        style: customThemeData(context)
                            .textTheme
                            .labelSmall!
                            .copyWith(
                              fontWeight: FontWeight.normal,
                              color: product.stock < 3 ? Colors.red : null,
                            ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Text(
                            'Price:',
                            style: customThemeData(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                  fontWeight: FontWeight.normal,
                                  color: CupertinoColors.black,
                                ),
                          ),
                          Text(
                            'Rs. ${product.mrp}',
                            style: customThemeData(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: CupertinoColors.black,
                                ),
                          ),
                          Text(
                            '/-',
                            style: customThemeData(context)
                                .textTheme
                                .displaySmall!
                                .copyWith(
                                  fontWeight: FontWeight.normal,
                                  color: CupertinoColors.black,
                                ),
                          ),
                        ],
                      ),

                      //     Row(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       spacing: 20,
                      //       children: [
                      //         IconButton(
                      //           onPressed: () {},
                      //           icon: Icon(
                      //             CupertinoIcons.minus_circle_fill,
                      //             color: Colors.red,
                      //             size: 40,
                      //           ),
                      //         ),
                      //         IconButton(
                      //           onPressed: () {},
                      //           icon: Icon(
                      //             CupertinoIcons.add_circled_solid,
                      //             color: Colors.green,
                      //             size: 40,
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
