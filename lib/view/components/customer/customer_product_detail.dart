import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/account.dart';
import '../../../controllers/supabase_storage.dart';
import '../../../models/product.dart';
import '../../../misc/constants.dart';
import '../../../misc/custom_theme_data.dart';

class CustomerProductDetail extends StatefulWidget {
  const CustomerProductDetail({super.key, required this.product});

  final Product product;

  @override
  State<CustomerProductDetail> createState() => _CustomerProductDetailState();
}

class _CustomerProductDetailState extends State<CustomerProductDetail> {
  Account account = Get.find<Account>(); // account controller
  SupabaseStorage supabaseStorage = Get.find<SupabaseStorage>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: account.isMobile.value
          ? AppBar(
              title: Text(
                widget.product.name,
                style: CustomThemeData.appThemeData.textTheme.labelMedium!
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
              if (!account.isMobile.value)
                Row(
                  spacing: 10,
                  children: [
                    IconButton(
                      onPressed: Get.back,
                      icon: Icon(CupertinoIcons.back),
                    ),
                    Expanded(
                      child: Text(
                        widget.product.name,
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
                      filePathName: '${widget.product.name.toLowerCase()}.jpg',
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 20,
                    children: [
                      Text(
                        widget.product.name,
                        style: CustomThemeData
                            .appThemeData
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
                            style: CustomThemeData
                                .appThemeData
                                .textTheme
                                .labelMedium!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                          Text(
                            widget.product.category,
                            style: CustomThemeData
                                .appThemeData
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
                            style: CustomThemeData
                                .appThemeData
                                .textTheme
                                .labelMedium!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                          Text(
                            '${widget.product.unitAmount} ${widget.product.unit}',
                            style: CustomThemeData
                                .appThemeData
                                .textTheme
                                .labelSmall!
                                .copyWith(fontWeight: FontWeight.normal),
                          ),
                        ],
                      ),

                      Text(
                        widget.product.stock < 3
                            ? widget.product.stock < 1
                                  ? 'Out of Stock'
                                  : 'Low stock'
                            : '${widget.product.stock.toInt()} left',
                        style: CustomThemeData
                            .appThemeData
                            .textTheme
                            .labelSmall!
                            .copyWith(
                              fontWeight: FontWeight.normal,
                              color: widget.product.stock < 3
                                  ? Colors.red
                                  : null,
                            ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Text(
                            'Price:',
                            style: CustomThemeData
                                .appThemeData
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                  fontWeight: FontWeight.normal,
                                  color: CupertinoColors.black,
                                ),
                          ),
                          Text(
                            'Rs. ${widget.product.mrp}',
                            style: CustomThemeData
                                .appThemeData
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: CupertinoColors.black,
                                ),
                          ),
                          Text(
                            '/-',
                            style: CustomThemeData
                                .appThemeData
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
