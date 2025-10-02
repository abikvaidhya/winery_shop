import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/cart.dart';
import 'package:winery_shop/models/product.dart' as product_model;
import 'package:winery_shop/controllers/product.dart';

class ProductsTile extends StatefulWidget {
  const ProductsTile({super.key, required this.product});

  final product_model.Product product;

  @override
  State<ProductsTile> createState() => _ProductsTileState();
}

class _ProductsTileState extends State<ProductsTile> {
  Product productController = Get.find<Product>();
  Cart cartController = Get.find<Cart>();

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.brown.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      hoverColor: Colors.brown,
      title: Text(widget.product.name),
      subtitle: Text('Rs. ${widget.product.mrp}'),
      trailing: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          IconButton(
            onPressed: () => cartController.updateCart(product: widget.product),
            icon: Icon(Icons.add_circle_outline),
          ),
          IconButton(
            onPressed: () =>
                cartController.updateCart(product: widget.product, add: false),
            icon: Icon(Icons.remove_circle_outline),
          ),
        ],
      ),
    );
  }
}
