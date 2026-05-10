import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../misc/custom_theme_data.dart';
import '../../models/category.dart';
import '../../controllers/inventory.dart';

class CategoryChips extends StatefulWidget {
  const CategoryChips({
    super.key,
    required this.category,
    this.isInventory = false,
  });

  final Category category;
  final bool isInventory;

  @override
  State<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends State<CategoryChips> {
  Inventory inventory = Get.find<Inventory>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ChoiceChip(
        elevation: 5,
        pressElevation: 10,
        selectedColor: Colors.brown.shade400,
        checkmarkColor: CupertinoColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        label: Text(
          widget.category.name.capitalizeFirst!,
          style: CustomThemeData.appThemeData.textTheme.bodyMedium!.copyWith(
            color:
                (inventory.selectedCategory.value != null &&
                    inventory.selectedCategory.value! == widget.category)
                ? CupertinoColors.white
                : Colors.brown,
          ),
        ),
        selected:
            (inventory.selectedCategory.value != null &&
            inventory.selectedCategory.value! == widget.category),
        onSelected: (v) {
          if (inventory.selectedCategory.value == null) {
            inventory.selectedCategory = widget.category.obs;
          } else if (inventory.selectedCategory.value != widget.category) {
            inventory.selectedCategory(widget.category);
          } else {
            inventory.selectedCategory = null.obs;
          }

          inventory.filterList(inventory: widget.isInventory);

          setState(() {});
        },
      ),
    );
  }
}
