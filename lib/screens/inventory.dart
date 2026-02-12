// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controllers/categories.dart';
// import '../controllers/inventory.dart' as controller_inventory;
// import '../controllers/dealer.dart' as controller_dealer;
// import '../models/category.dart';
// import '../models/dealer.dart';
// import '../models/product.dart';
// import 'components/products_tile.dart';
//
// class Inventory extends StatefulWidget {
//   const Inventory({super.key});
//
//   @override
//   State<Inventory> createState() => _InventoryState();
// }
//
// class _InventoryState extends State<Inventory> {
//   final searchKey = GlobalKey<FormState>();
//   controller_inventory.Inventory inventory =
//       Get.find<controller_inventory.Inventory>();
//   controller_dealer.Dealer dealers = Get.put(controller_dealer.Dealer());
//   Categories categories = Get.find<Categories>();
//
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//     Get.delete<controller_dealer.Dealer>();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Inventory'),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             onPressed: () {
//               Get.to(
//                 () => productDetail(),
//               )!.whenComplete(() {});
//             },
//             icon: Icon(Icons.add, size: 25),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 15.0),
//           child: Column(
//             spacing: 20,
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: Container(
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(color: Colors.brown),
//                       ),
//                       child: Form(
//                         key: searchKey,
//                         child: TextFormField(
//                           controller: inventory.searchController.value,
//                           decoration: InputDecoration(
//                             hintText: 'Item name',
//                             labelText: 'Search',
//                             contentPadding: EdgeInsets.all(15),
//                             border: InputBorder.none,
//                             suffix: IconButton(
//                               onPressed: () {
//                                 FocusManager.instance.primaryFocus?.unfocus();
//                                 inventory.searchController.value.clear();
//                                 inventory.filteredList.clear();
//                               },
//                               icon: Icon(Icons.clear),
//                             ),
//                           ),
//                           onFieldSubmitted: (value) {
//                             if (value.trim().isNotEmpty) {
//                               inventory.fetchProducts();
//                             } else {
//                               inventory.filteredList.clear();
//                             }
//                           },
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//
//               Obx(
//                 () => (inventory.loading.value)
//                     ? Center(child: CircularProgressIndicator())
//                     : ListView.separated(
//                         padding: EdgeInsets.only(bottom: 20),
//                         physics: NeverScrollableScrollPhysics(),
//                         itemCount: inventory.filteredList.length,
//                         shrinkWrap: true,
//                         itemBuilder: (BuildContext context, int index) {
//                           return ProductsTile(
//                             product: inventory.filteredList[index],
//                             isInventory: true,
//                           );
//                         },
//                         separatorBuilder: (BuildContext context, int index) {
//                           return SizedBox(height: 20);
//                         },
//                       ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   productDetail({Product? product}) async {
//     final formKey = GlobalKey<FormState>();
//     RxBool includeVat = false.obs;
//
//     if (product != null) {
//       inventory.name.value.text = product.name;
//       inventory.landingPrice.value.text = product.retailPrice.toStringAsFixed(
//         2,
//       );
//       inventory.retailPrice.value.text =
//           (double.parse(inventory.landingPrice.value.text) +
//               (0.13 * double.parse(inventory.landingPrice.value.text)))
//               .toStringAsFixed(2);
//       inventory.mrp.value.text = product.mrp.toStringAsFixed(2);
//       inventory.category.value.text = product.category;
//       inventory.stock.value.text = product.stock.toString();
//
//       await dealers.getDealers();
//
//       debugPrint('>> ${product.category}');
//
//       inventory.dealer.value.text = dealers.filteredDealers
//           .firstWhere(
//             (d) => d.name.toLowerCase() == product.dealer.toLowerCase(),
//       )
//           .name;
//     }
//
//     includeVat(product == null ? false : product.includeVat);
//
//     return Get.defaultDialog(
//       title: 'PRODUCT DETAIL',
//       content: Center(
//         child: Container(
//           padding: const EdgeInsets.all(20.0),
//           width: MediaQuery.sizeOf(context).width / 1.5,
//           child: IntrinsicHeight(
//             child: Form(
//               key: formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 spacing: 20,
//                 children: [
//                   Text(
//                     'Add New Product',
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//
//                   Row(
//                     spacing: 20,
//                     children: [
//                       // name
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: Colors.brown),
//                           ),
//                           child: Obx(
//                                 () => TextFormField(
//                               controller: inventory.name.value,
//                               textInputAction: TextInputAction.next,
//                               decoration: InputDecoration(
//                                 hintText: 'Barahsinghe Pilsner 330ml',
//                                 labelText: 'ITEM NAME',
//                                 hintStyle: TextStyle(
//                                   fontStyle: FontStyle.italic,
//                                 ),
//                                 contentPadding: EdgeInsets.all(15),
//                                 border: InputBorder.none,
//                               ),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter name of the product!';
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       // qty
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: Colors.brown),
//                           ),
//                           child: Obx(
//                                 () => TextFormField(
//                               keyboardType: TextInputType.numberWithOptions(
//                                 decimal: true,
//                                 signed: false,
//                               ),
//                               controller: inventory.stock.value,
//                               textInputAction: TextInputAction.done,
//                               decoration: InputDecoration(
//                                 hintText: '0, 1, 2, ...',
//                                 labelText: 'STOCK COUNT',
//                                 hintStyle: TextStyle(
//                                   fontStyle: FontStyle.italic,
//                                 ),
//                                 contentPadding: EdgeInsets.all(15),
//                                 border: InputBorder.none,
//                               ),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter the stock quantity!';
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   // landing price (cog)
//                   Row(
//                     spacing: 20,
//                     children: [
//                       // cost
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: Colors.brown),
//                           ),
//                           child: Obx(
//                                 () => TextFormField(
//                               keyboardType: TextInputType.numberWithOptions(
//                                 decimal: true,
//                                 signed: false,
//                               ),
//                               controller: inventory.landingPrice.value,
//                               textInputAction: TextInputAction.next,
//                               decoration: InputDecoration(
//                                 hintText: '605.67',
//                                 hintStyle: TextStyle(
//                                   fontStyle: FontStyle.italic,
//                                 ),
//                                 labelText: 'COG',
//                                 contentPadding: EdgeInsets.all(15),
//                                 border: InputBorder.none,
//                               ),
//                               onFieldSubmitted: (v) {
//                                 inventory.retailPrice.value.text =
//                                     (double.parse(v) +
//                                         (0.13 * double.parse(v)))
//                                         .toStringAsFixed(2);
//                               },
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter rate for the item!';
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       Obx(
//                             () => Row(
//                           children: [
//                             Checkbox(
//                               value: includeVat.value,
//                               onChanged: (bool? newValue) {
//                                 includeVat(newValue);
//                               },
//                             ),
//                             Text('VAT'),
//                           ],
//                         ),
//                       ),
//
//                       // cost with VAT
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: Colors.brown),
//                           ),
//                           child: Obx(
//                                 () => TextFormField(
//                               enabled: includeVat.value,
//                               onTap: () {
//                                 inventory.retailPrice.value.text =
//                                     (double.parse(
//                                       inventory
//                                           .landingPrice
//                                           .value
//                                           .text,
//                                     ) +
//                                         (0.13 *
//                                             double.parse(
//                                               inventory
//                                                   .landingPrice
//                                                   .value
//                                                   .text,
//                                             )))
//                                         .toStringAsFixed(2);
//                               },
//                               keyboardType: TextInputType.numberWithOptions(
//                                 decimal: true,
//                                 signed: false,
//                               ),
//                               controller: inventory.retailPrice.value,
//                               textInputAction: TextInputAction.next,
//                               readOnly: true,
//                               decoration: InputDecoration(
//                                 hintText: '605.67',
//                                 hintStyle: TextStyle(
//                                   fontStyle: FontStyle.italic,
//                                 ),
//                                 labelText: 'COG w VAT',
//                                 contentPadding: EdgeInsets.all(15),
//                                 border: InputBorder.none,
//                               ),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter rate for the item!';
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       // mrp
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: Colors.brown),
//                           ),
//                           child: Obx(
//                                 () => TextFormField(
//                               keyboardType: TextInputType.numberWithOptions(
//                                 decimal: true,
//                                 signed: false,
//                               ),
//                               controller: inventory.mrp.value,
//                               textInputAction: TextInputAction.next,
//                               decoration: InputDecoration(
//                                 hintText: '650.00',
//                                 hintStyle: TextStyle(
//                                   fontStyle: FontStyle.italic,
//                                 ),
//                                 labelText: 'MRP',
//                                 contentPadding: EdgeInsets.all(15),
//                                 border: InputBorder.none,
//                               ),
//                               validator: (value) {
//                                 if (value == null || value.isEmpty) {
//                                   return 'Please enter MRP for the item';
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   Row(
//                     spacing: 20,
//                     children: [
//                       // category
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: Colors.brown),
//                           ),
//                           child: DropdownButtonHideUnderline(
//                             child: Obx(
//                                   () => DropdownButton(
//                                 value: inventory.category.value.text.isEmpty
//                                     ? null
//                                     : inventory.category.value.text,
//                                 padding: EdgeInsets.symmetric(
//                                   horizontal: 15,
//                                   vertical: 7,
//                                 ),
//                                 isExpanded: false,
//                                 hint: Text(
//                                   'Select item category',
//                                   style: TextStyle(
//                                     fontStyle: FontStyle.italic,
//                                   ),
//                                 ),
//                                 icon: const Icon(Icons.keyboard_arrow_down),
//                                 items: categories.categories.map((
//                                     Category category,
//                                     ) {
//                                   return DropdownMenuItem(
//                                     value: category.name,
//                                     child: Text(category.name),
//                                   );
//                                 }).toList(),
//                                 onChanged: (String? newValue) {
//                                   inventory.category.value.text = newValue!;
//                                   debugPrint(
//                                     '>> selected category: ${inventory.category.value.text}',
//                                   );
//                                   inventory.category.refresh();
//
//                                   dealers.getDealers();
//
//                                   dealers.filteredDealers.refresh();
//                                 },
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       // vendors
//                       Expanded(
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: Colors.brown),
//                           ),
//                           child: DropdownButtonHideUnderline(
//                             child: Obx(
//                                   () => (dealers.loadingDealers.value)
//                                   ? Center(child: CircularProgressIndicator())
//                                   : DropdownButton(
//                                 value:
//                                 inventory.dealer.value.text.isEmpty
//                                     ? null
//                                     : inventory.dealer.value.text,
//                                 padding: EdgeInsets.symmetric(
//                                   horizontal: 15,
//                                   vertical: 7,
//                                 ),
//                                 isExpanded: false,
//                                 hint: Text(
//                                   'Select vendors',
//                                   style: TextStyle(
//                                     fontStyle: FontStyle.italic,
//                                   ),
//                                 ),
//                                 icon: const Icon(
//                                   Icons.keyboard_arrow_down,
//                                 ),
//                                 items: dealers.filteredDealers.map((
//                                     Dealer dealer,
//                                     ) {
//                                   return DropdownMenuItem(
//                                     value: dealer.name,
//                                     child: Text(dealer.name),
//                                   );
//                                 }).toList(),
//                                 onChanged: (String? newValue) {
//                                   inventory.dealer.value.text =
//                                   newValue!;
//                                   debugPrint(
//                                     '>> selected vendor: ${inventory.dealer.value.text}',
//                                   );
//                                   inventory.dealer.refresh();
//                                 },
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   // action buttons
//                   Obx(
//                         () => Row(
//                       spacing: 30,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: (inventory.processing.value)
//                           ? [CircularProgressIndicator()]
//                           : [
//                         ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.red,
//                             padding: EdgeInsets.symmetric(
//                               vertical: 15,
//                               horizontal: 30,
//                             ),
//                           ),
//                           onPressed: () {
//                             inventory.name.value.clear();
//                             inventory.landingPrice.value.clear();
//                             inventory.mrp.value.clear();
//                             inventory.category.value.clear();
//                             inventory.dealer.value.clear();
//                             inventory.stock.value.clear();
//                             Get.back();
//                           },
//                           child: Text(
//                             'Cancel',
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 22,
//                             ),
//                           ),
//                         ),
//                         ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.green,
//                             padding: EdgeInsets.symmetric(
//                               vertical: 15,
//                               horizontal: 30,
//                             ),
//                           ),
//                           onPressed: () async {
//                             if (product == null) {
//                               await inventory
//                                   .addNewProduct(
//                                 product: Product(
//                                   id: -1,
//                                   qty: int.parse(
//                                     inventory.stock.value.text,
//                                   ),
//                                   stock: int.parse(
//                                     inventory.stock.value.text,
//                                   ),
//                                   name: inventory.name.value.text,
//                                   dealer:
//                                   inventory.dealer.value.text,
//                                   category:
//                                   inventory.category.value.text,
//                                   retailPrice: double.parse(
//                                     inventory
//                                         .landingPrice
//                                         .value
//                                         .text,
//                                   ),
//                                   mrp: double.parse(
//                                     inventory.mrp.value.text,
//                                   ),
//                                   includeVat: includeVat.value,
//                                 ),
//                               )
//                                   .then((e) {
//                                 if (e) {
//                                   inventory.name.value.clear();
//                                   inventory.landingPrice.value
//                                       .clear();
//                                   inventory.mrp.value.clear();
//                                   inventory.category.value.clear();
//                                   inventory.dealer.value.clear();
//                                   inventory.stock.value.clear();
//
//                                   ScaffoldMessenger.of(
//                                     context,
//                                   ).showSnackBar(
//                                     SnackBar(
//                                       content: const Text(
//                                         'Yay! New item added!',
//                                       ),
//                                     ),
//                                   );
//
//                                   Get.back();
//                                 }
//                               });
//                             } else {
//                               Product tempProduct = product;
//                               tempProduct.id = product.id;
//                               tempProduct.qty = int.parse(
//                                 inventory.stock.value.text,
//                               );
//                               tempProduct.stock = int.parse(
//                                 inventory.stock.value.text,
//                               );
//                               tempProduct.name =
//                                   inventory.name.value.text;
//                               tempProduct.dealer =
//                                   inventory.dealer.value.text;
//                               tempProduct.category =
//                                   inventory.category.value.text;
//                               tempProduct.retailPrice = double.parse(
//                                 inventory.landingPrice.value.text,
//                               );
//                               tempProduct.mrp = double.parse(
//                                 inventory.mrp.value.text,
//                               );
//                               tempProduct.includeVat = includeVat.value;
//
//                               await inventory
//                                   .updateSalesProduct(
//                                 product: tempProduct,
//                               )
//                                   .then((e) {
//                                 inventory.name.value.clear();
//                                 inventory.landingPrice.value
//                                     .clear();
//                                 inventory.mrp.value.clear();
//                                 inventory.category.value.clear();
//                                 inventory.dealer.value.clear();
//                                 inventory.stock.value.clear();
//                                 ScaffoldMessenger.of(
//                                   context,
//                                 ).showSnackBar(
//                                   SnackBar(
//                                     content: const Text(
//                                       'Item updated!',
//                                     ),
//                                   ),
//                                 );
//                                 Get.back();
//                               })
//                                   .catchError((e) {
//                                 ScaffoldMessenger.of(
//                                   context,
//                                 ).showSnackBar(
//                                   SnackBar(
//                                     content: Text(
//                                       'Error! ${e.toString()}',
//                                     ),
//                                   ),
//                                 );
//                               });
//                             }
//                           },
//                           child: Text(
//                             (product == null) ? 'Save' : 'Update',
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 22,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
// }
