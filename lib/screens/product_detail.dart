// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controllers/dealer.dart' as controller_dealer;
// import '../models/dealer.dart';
// import '../models/product.dart';
// import '../controllers/categories.dart';
// import '../controllers/inventory.dart';
// import '../models/category.dart';
//
// class ProductDetail extends StatefulWidget {
//   const ProductDetail({super.key, this.product});
//
//   final Product? product;
//
//   @override
//   State<ProductDetail> createState() => _ProductDetailState();
// }
//
// class _ProductDetailState extends State<ProductDetail> {
//   final _formKey = GlobalKey<FormState>();
//   Inventory inventory = Get.find<Inventory>();
//   Categories categories = Get.find<Categories>();
//   controller_dealer.Dealer dealer = Get.find<controller_dealer.Dealer>();
//   RxBool includeVat = false.obs;
//
//   @override
//   initState() {
//     super.initState();
//     setItem();
//   }
//
//   setItem() async {
//     if (widget.product != null) {
//       inventory.name.value.text = widget.product!.name;
//       inventory.landingPrice.value.text = widget.product!.retailPrice
//           .toStringAsFixed(2);
//       inventory.retailPrice.value.text =
//           (double.parse(inventory.landingPrice.value.text) +
//               (0.13 * double.parse(inventory.landingPrice.value.text)))
//               .toStringAsFixed(2);
//       inventory.mrp.value.text = widget.product!.mrp.toStringAsFixed(2);
//       inventory.category.value.text = widget.product!.category;
//       inventory.stock.value.text = widget.product!.stock.toString();
//
//       await dealer.getDealers();
//
//       debugPrint('>> ${widget.product!.category}');
//
//       inventory.dealer.value.text = dealer.filteredDealers
//           .firstWhere(
//             (d) => d.name.toLowerCase() == widget.product!.dealer.toLowerCase(),
//       )
//           .name;
//     }
//
//     includeVat(widget.product == null ? false : widget.product!.includeVat);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return
//     Scaffold(
//       backgroundColor: Colors.brown.shade100,
//       body: Center(
//         child: Card(
//           elevation: 10,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(30),
//           ),
//           margin: EdgeInsets.all(10),
//           child: Container(
//             padding: const EdgeInsets.all(20.0),
//             width: MediaQuery
//                 .sizeOf(context)
//                 .width / 1.5,
//             child: IntrinsicHeight(
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   spacing: 20,
//                   children: [
//                     Text(
//                       'Add New Product',
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//
//                     Row(
//                       spacing: 20,
//                       children: [
//                         // name
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(color: Colors.brown),
//                             ),
//                             child: Obx(
//                                   () =>
//                                   TextFormField(
//                                     controller: inventory.name.value,
//                                     textInputAction: TextInputAction.next,
//                                     decoration: InputDecoration(
//                                       hintText: 'Barahsinghe Pilsner 330ml',
//                                       labelText: 'ITEM NAME',
//                                       hintStyle: TextStyle(
//                                         fontStyle: FontStyle.italic,
//                                       ),
//                                       contentPadding: EdgeInsets.all(15),
//                                       border: InputBorder.none,
//                                     ),
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return 'Please enter name of the product!';
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                             ),
//                           ),
//                         ),
//
//                         // qty
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(color: Colors.brown),
//                             ),
//                             child: Obx(
//                                   () =>
//                                   TextFormField(
//                                     keyboardType: TextInputType
//                                         .numberWithOptions(
//                                       decimal: true,
//                                       signed: false,
//                                     ),
//                                     controller: inventory.stock.value,
//                                     textInputAction: TextInputAction.done,
//                                     decoration: InputDecoration(
//                                       hintText: '0, 1, 2, ...',
//                                       labelText: 'STOCK COUNT',
//                                       hintStyle: TextStyle(
//                                         fontStyle: FontStyle.italic,
//                                       ),
//                                       contentPadding: EdgeInsets.all(15),
//                                       border: InputBorder.none,
//                                     ),
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return 'Please enter the stock quantity!';
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     // landing price (cog)
//                     Row(
//                       spacing: 20,
//                       children: [
//                         // cost
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(color: Colors.brown),
//                             ),
//                             child: Obx(
//                                   () =>
//                                   TextFormField(
//                                     keyboardType: TextInputType
//                                         .numberWithOptions(
//                                       decimal: true,
//                                       signed: false,
//                                     ),
//                                     controller: inventory.landingPrice.value,
//                                     textInputAction: TextInputAction.next,
//                                     decoration: InputDecoration(
//                                       hintText: '605.67',
//                                       hintStyle: TextStyle(
//                                         fontStyle: FontStyle.italic,
//                                       ),
//                                       labelText: 'COG',
//                                       contentPadding: EdgeInsets.all(15),
//                                       border: InputBorder.none,
//                                     ),
//                                     onFieldSubmitted: (v) {
//                                       inventory.retailPrice.value.text =
//                                           (double.parse(v) +
//                                               (0.13 * double.parse(v)))
//                                               .toStringAsFixed(2);
//                                     },
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return 'Please enter rate for the item!';
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                             ),
//                           ),
//                         ),
//
//                         Obx(
//                               () =>
//                               Row(
//                                 children: [
//                                   Checkbox(
//                                     value: includeVat.value,
//                                     onChanged: (bool? newValue) {
//                                       includeVat(newValue);
//                                     },
//                                   ),
//                                   Text('VAT'),
//                                 ],
//                               ),
//                         ),
//
//                         // cost with VAT
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(color: Colors.brown),
//                             ),
//                             child: Obx(
//                                   () =>
//                                   TextFormField(
//                                     enabled: includeVat.value,
//                                     onTap: () {
//                                       inventory.retailPrice.value.text =
//                                           (double.parse(
//                                             inventory
//                                                 .landingPrice
//                                                 .value
//                                                 .text,
//                                           ) +
//                                               (0.13 *
//                                                   double.parse(
//                                                     inventory
//                                                         .landingPrice
//                                                         .value
//                                                         .text,
//                                                   )))
//                                               .toStringAsFixed(2);
//                                     },
//                                     keyboardType: TextInputType
//                                         .numberWithOptions(
//                                       decimal: true,
//                                       signed: false,
//                                     ),
//                                     controller: inventory.retailPrice.value,
//                                     textInputAction: TextInputAction.next,
//                                     readOnly: true,
//                                     decoration: InputDecoration(
//                                       hintText: '605.67',
//                                       hintStyle: TextStyle(
//                                         fontStyle: FontStyle.italic,
//                                       ),
//                                       labelText: 'COG w VAT',
//                                       contentPadding: EdgeInsets.all(15),
//                                       border: InputBorder.none,
//                                     ),
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return 'Please enter rate for the item!';
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                             ),
//                           ),
//                         ),
//
//                         // mrp
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(color: Colors.brown),
//                             ),
//                             child: Obx(
//                                   () =>
//                                   TextFormField(
//                                     keyboardType: TextInputType
//                                         .numberWithOptions(
//                                       decimal: true,
//                                       signed: false,
//                                     ),
//                                     controller: inventory.mrp.value,
//                                     textInputAction: TextInputAction.next,
//                                     decoration: InputDecoration(
//                                       hintText: '650.00',
//                                       hintStyle: TextStyle(
//                                         fontStyle: FontStyle.italic,
//                                       ),
//                                       labelText: 'MRP',
//                                       contentPadding: EdgeInsets.all(15),
//                                       border: InputBorder.none,
//                                     ),
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return 'Please enter MRP for the item';
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     Row(
//                       spacing: 20,
//                       children: [
//                         // category
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(color: Colors.brown),
//                             ),
//                             child: DropdownButtonHideUnderline(
//                               child: Obx(
//                                     () =>
//                                     DropdownButton(
//                                       value: inventory.category.value.text
//                                           .isEmpty
//                                           ? null
//                                           : inventory.category.value.text,
//                                       padding: EdgeInsets.symmetric(
//                                         horizontal: 15,
//                                         vertical: 7,
//                                       ),
//                                       isExpanded: false,
//                                       hint: Text(
//                                         'Select item category',
//                                         style: TextStyle(
//                                           fontStyle: FontStyle.italic,
//                                         ),
//                                       ),
//                                       icon: const Icon(
//                                           Icons.keyboard_arrow_down),
//                                       items: categories.categories.map((
//                                           Category category,) {
//                                         return DropdownMenuItem(
//                                           value: category.name,
//                                           child: Text(category.name),
//                                         );
//                                       }).toList(),
//                                       onChanged: (String? newValue) {
//                                         inventory.category.value.text =
//                                         newValue!;
//                                         debugPrint(
//                                           '>> selected category: ${inventory
//                                               .category.value.text}',
//                                         );
//                                         inventory.category.refresh();
//
//                                         dealer.getDealers();
//
//                                         dealer.filteredDealers.refresh();
//                                       },
//                                     ),
//                               ),
//                             ),
//                           ),
//                         ),
//
//                         // vendors
//                         Expanded(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(color: Colors.brown),
//                             ),
//                             child: DropdownButtonHideUnderline(
//                               child: Obx(
//                                     () =>
//                                 (dealer.loadingDealers.value)
//                                     ? Center(child: CircularProgressIndicator())
//                                     : DropdownButton(
//                                   value:
//                                   inventory.dealer.value.text.isEmpty
//                                       ? null
//                                       : inventory.dealer.value.text,
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 15,
//                                     vertical: 7,
//                                   ),
//                                   isExpanded: false,
//                                   hint: Text(
//                                     'Select vendors',
//                                     style: TextStyle(
//                                       fontStyle: FontStyle.italic,
//                                     ),
//                                   ),
//                                   icon: const Icon(
//                                     Icons.keyboard_arrow_down,
//                                   ),
//                                   items: dealer.filteredDealers.map((
//                                       Dealer dealer,) {
//                                     return DropdownMenuItem(
//                                       value: dealer.name,
//                                       child: Text(dealer.name),
//                                     );
//                                   }).toList(),
//                                   onChanged: (String? newValue) {
//                                     inventory.dealer.value.text =
//                                     newValue!;
//                                     debugPrint(
//                                       '>> selected vendor: ${inventory.dealer
//                                           .value.text}',
//                                     );
//                                     inventory.dealer.refresh();
//                                   },
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     // action buttons
//                     Obx(
//                           () =>
//                           Row(
//                             spacing: 30,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: (inventory.processing.value)
//                                 ? [CircularProgressIndicator()]
//                                 : [
//                               ElevatedButton(
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.red,
//                                   padding: EdgeInsets.symmetric(
//                                     vertical: 15,
//                                     horizontal: 30,
//                                   ),
//                                 ),
//                                 onPressed: () {
//                                   inventory.name.value.clear();
//                                   inventory.landingPrice.value.clear();
//                                   inventory.mrp.value.clear();
//                                   inventory.category.value.clear();
//                                   inventory.dealer.value.clear();
//                                   inventory.stock.value.clear();
//                                   Get.back();
//                                 },
//                                 child: Text(
//                                   'Cancel',
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 22,
//                                   ),
//                                 ),
//                               ),
//                               ElevatedButton(
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.green,
//                                   padding: EdgeInsets.symmetric(
//                                     vertical: 15,
//                                     horizontal: 30,
//                                   ),
//                                 ),
//                                 onPressed: () async {
//                                   if (widget.product == null) {
//                                     await inventory
//                                         .addNewProduct(
//                                       product: Product(
//                                         id: -1,
//                                         qty: int.parse(
//                                           inventory.stock.value.text,
//                                         ),
//                                         stock: int.parse(
//                                           inventory.stock.value.text,
//                                         ),
//                                         name: inventory.name.value.text,
//                                         dealer:
//                                         inventory.dealer.value.text,
//                                         category:
//                                         inventory.category.value.text,
//                                         retailPrice: double.parse(
//                                           inventory
//                                               .landingPrice
//                                               .value
//                                               .text,
//                                         ),
//                                         mrp: double.parse(
//                                           inventory.mrp.value.text,
//                                         ),
//                                         includeVat: includeVat.value,
//                                       ),
//                                     )
//                                         .then((e) {
//                                       if (e) {
//                                         inventory.name.value.clear();
//                                         inventory.landingPrice.value
//                                             .clear();
//                                         inventory.mrp.value.clear();
//                                         inventory.category.value.clear();
//                                         inventory.dealer.value.clear();
//                                         inventory.stock.value.clear();
//                                         ScaffoldMessenger.of(
//                                           context,
//                                         ).showSnackBar(
//                                           SnackBar(
//                                             content: const Text(
//                                               'Yay! New item added!',
//                                             ),
//                                           ),
//                                         );
//                                         Get.back();
//                                       }
//                                     });
//                                   } else {
//                                     Product tempProduct = widget.product!;
//                                     tempProduct.id = widget.product!.id;
//                                     tempProduct.qty = int.parse(
//                                       inventory.stock.value.text,
//                                     );
//                                     tempProduct.stock = int.parse(
//                                       inventory.stock.value.text,
//                                     );
//                                     tempProduct.name =
//                                         inventory.name.value.text;
//                                     tempProduct.dealer =
//                                         inventory.dealer.value.text;
//                                     tempProduct.category =
//                                         inventory.category.value.text;
//                                     tempProduct.retailPrice = double.parse(
//                                       inventory.landingPrice.value.text,
//                                     );
//                                     tempProduct.mrp = double.parse(
//                                       inventory.mrp.value.text,
//                                     );
//                                     tempProduct.includeVat = includeVat.value;
//
//                                     await inventory
//                                         .updateSalesProduct(
//                                       product: tempProduct,
//                                     )
//                                         .then((e) {
//                                       inventory.name.value.clear();
//                                       inventory.landingPrice.value
//                                           .clear();
//                                       inventory.mrp.value.clear();
//                                       inventory.category.value.clear();
//                                       inventory.dealer.value.clear();
//                                       inventory.stock.value.clear();
//                                       ScaffoldMessenger.of(
//                                         context,
//                                       ).showSnackBar(
//                                         SnackBar(
//                                           content: const Text(
//                                             'Item updated!',
//                                           ),
//                                         ),
//                                       );
//                                       Get.back();
//                                     })
//                                         .catchError((e) {
//                                       ScaffoldMessenger.of(
//                                         context,
//                                       ).showSnackBar(
//                                         SnackBar(
//                                           content: Text(
//                                             'Error! ${e.toString()}',
//                                           ),
//                                         ),
//                                       );
//                                     });
//                                   }
//                                 },
//                                 child: Text(
//                                   (widget.product == null)
//                                       ? 'Save'
//                                       : 'Update',
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 22,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
