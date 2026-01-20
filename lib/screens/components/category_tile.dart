import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/inventory.dart';
import 'package:winery_shop/misc/constants.dart';
import 'package:winery_shop/models/category.dart';
import '../product_list.dart';

class CategoryTile extends StatefulWidget {
  const CategoryTile({super.key, required this.category});

  final Category category;

  @override
  State<CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<CategoryTile> {
  Inventory inventory = Get.find<Inventory>();
  RxDouble tileElevation = 2.0.obs,
      textScale = 1.2.obs,
      containerHeight = 80.0.obs,
      containerWidth = 140.0.obs;
  Rx<Color> containerBg = Colors.black54.obs;
  RxBool isHovered = false.obs;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (event) {
        tileElevation(8.0);
        containerBg(Colors.black54);
        textScale(1.5);
        containerHeight(200);
        containerWidth(200);
        isHovered(true);
        // debugPrint('>> image URL: ${widget.category.svg}');
      },
      onExit: (event) {
        tileElevation(2.0);
        containerBg(Colors.black45);
        textScale(1.2);
        containerHeight(80.0);
        containerWidth(140.0);
        isHovered(false);
      },
      child: Obx(
        () => OpenContainer(
          transitionDuration: Duration(milliseconds: 400),
          closedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(15)),
          ),
          closedElevation: tileElevation.value,
          closedBuilder: (BuildContext context, void Function() action) =>
              SizedBox(
                height: 200,
                width: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SvgPicture.asset(
                      '$assetsFolder/$imageFolder/${widget.category.name}.svg',
                      fit: isHovered.value ? BoxFit.contain : BoxFit.cover,
                    ),
                    AnimatedContainer(
                      height: containerHeight.value,
                      width: containerWidth.value,
                      decoration: BoxDecoration(
                        color: containerBg.value,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      duration: Duration(milliseconds: 40),
                      child: Center(
                        child: Text(
                          widget.category.name.toUpperCase(),
                          style: TextStyle(color: Colors.white),
                          textScaler: TextScaler.linear(textScale.value),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          onClosed: (val) {
            inventory.searchController.value.clear();
            inventory.filteredList.clear();
          },
          openBuilder:
              (
                BuildContext context,
                void Function({Object? returnValue}) action,
              ) {
                inventory.selectedCategory = widget.category.obs;
                return ProductList(productQuery: widget.category.name);
              },
        ),
      ),
    );
  }
}
