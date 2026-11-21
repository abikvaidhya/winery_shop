import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/inventory.dart';
import '../../misc/custom_theme_data.dart';
import '../../models/category.dart';

class CategoryChips extends StatelessWidget {
  CategoryChips({super.key, required this.category, this.isInventory = false});

  final Category category;
  final bool isInventory;
  final Inventory inventory = Get.find<Inventory>();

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
          category.name.capitalizeFirst!,
          style: customThemeData(context).textTheme.bodyMedium!.copyWith(
            color:
                (inventory.selectedCategory.value != null &&
                    inventory.selectedCategory.value! == category)
                ? CupertinoColors.white
                : Colors.brown,
          ),
        ),
        selected:
            (inventory.selectedCategory.value != null &&
            inventory.selectedCategory.value! == category),
        onSelected: (v) {
          if (inventory.selectedCategory.value == null) {
            inventory.selectedCategory = category.obs;
          } else if (inventory.selectedCategory.value != category) {
            inventory.selectedCategory(category);
          } else {
            inventory.selectedCategory = null.obs;
          }

          inventory.filterList(inventory: isInventory);
        },
      ),
    );
  }
}
