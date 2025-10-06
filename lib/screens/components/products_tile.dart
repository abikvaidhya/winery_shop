import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/controllers/cart.dart';
import 'package:winery_shop/models/product.dart' as product_model;
import 'package:winery_shop/controllers/product.dart';
import 'package:winery_shop/screens/product_detail.dart';

class ProductsTile extends StatefulWidget {
  const ProductsTile({
    super.key,
    required this.product,
    this.isInventory = false,
  });

  final product_model.Product product;
  final bool isInventory;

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
      onTap: () => widget.isInventory
          ? Get.to(() => ProductDetail(product: widget.product))
          : null,
      subtitle: Text(
        (widget.isInventory)
            ? 'Rs. ${widget.product.mrp} | Stock: ${widget.product.stock}'
            : 'Rs. ${widget.product.mrp}',
      ),
      trailing: (widget.isInventory)
          ? null
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                IconButton(
                  onPressed: () =>
                      cartController.updateCart(product: widget.product),
                  icon: Icon(Icons.add_circle_outline),
                ),
                IconButton(
                  onPressed: () => cartController.updateCart(
                    product: widget.product,
                    add: false,
                  ),
                  icon: Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
    );
  }
}
