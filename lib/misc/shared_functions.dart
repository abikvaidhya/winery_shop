import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/view/home.dart';
import '../controllers/account.dart' as controller_account;
import '../controllers/cart.dart' as controller_cart;
import '../controllers/categories.dart' as controller_category;
import '../controllers/inventory.dart' as controller_inventory;
import '../models/product.dart';
import 'constants.dart';

class SharedFunctions {
  loginPopUp({required BuildContext context}) {
    controller_account.Account account =
        Get.find<controller_account.Account>(); // account controller\

    debugPrint('>> login');

    return Get.defaultDialog(
      title: "",
      barrierDismissible: true,
      radius: 20,
      contentPadding: EdgeInsets.all(20),
      confirm: Obx(
        () => GestureDetector(
          onTap: () => submitLogin(context: context),
          child: Container(
            width: 120,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.brown.shade400,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(width: 1, color: Colors.brown.shade200),
            ),
            child: Center(
              child: account.processing.value
                  ? CircularProgressIndicator(color: CupertinoColors.white)
                  : Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: CupertinoColors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 20,
          children: [
            Image.asset(logoNoBg, height: 200),

            Container(
              width: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(width: 1, color: Colors.brown.shade200),
              ),
              child: TextField(
                controller: account.userId.value,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  suffix: IconButton(
                    onPressed: () => account.userId.value.clear(),
                    icon: Icon(Icons.clear),
                  ),
                  labelText: 'Username',
                  contentPadding: EdgeInsets.all(15),
                  border: InputBorder.none,
                ),
              ),
            ),

            Container(
              width: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(width: 1, color: Colors.brown.shade200),
              ),
              child: Obx(
                () => TextField(
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: account.obscure.value,
                  controller: account.password.value,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    suffix: IconButton(
                      onPressed: () => account.password.value.clear(),
                      icon: Icon(Icons.clear),
                    ),
                    prefix: GestureDetector(
                      onTap: () => account.obscure(!account.obscure.value),
                      child: Icon(
                        account.obscure.value
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 16,
                      ),
                    ),
                    labelText: 'Password',
                    contentPadding: EdgeInsets.all(15),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (value) => submitLogin(context: context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  accountPopUp() {
    controller_account.Account account =
        Get.find<controller_account.Account>(); // account controller
    controller_inventory.Inventory inventory =
        Get.find<controller_inventory.Inventory>(); // inventory controller
    controller_category.Categories categories =
        Get.find<controller_category.Categories>(); // categories controller
    controller_cart.Cart cart =
        Get.find<controller_cart.Cart>(); // cart controller

    debugPrint('>> account');
    return Get.defaultDialog(
      title: "EDIT ACCOUNT",
      barrierDismissible: true,
      radius: 20,
      contentPadding: EdgeInsets.all(20),

      confirm: GestureDetector(
        onTap: () {
          account.logout();
          // setState(() {
          categories.fetchAllCategories();
          inventory.initializeInventoryHiveBox();
          cart.clearCart(home: true);
          account.userId.value.clear();
          account.password.value.clear();
          // });
          Get.offAll(() => Home());
        },
        child: Container(
          width: 120,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.brown.shade400,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(width: 1, color: Colors.brown.shade200),
          ),
          child: Center(
            child: Text(
              'Logout',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.white,
              ),
            ),
          ),
        ),
      ),
      content: SizedBox(
        width: 450,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 20,
          children: [
            Image.asset(logoNoBg, height: 200),

            Container(
              width: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(width: 1, color: Colors.brown.shade200),
              ),
              child: TextField(
                controller: TextEditingController(
                  text: account.appUser!.email!,
                ),
                keyboardType: TextInputType.emailAddress,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  contentPadding: EdgeInsets.all(15),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  submitLogin({required BuildContext context}) async {
    controller_account.Account account =
        Get.find<controller_account.Account>(); // account controller
    controller_inventory.Inventory inventory =
        Get.find<controller_inventory.Inventory>(); // inventory controller
    controller_category.Categories categories =
        Get.find<controller_category.Categories>(); // categories controller
    controller_cart.Cart cart =
        Get.find<controller_cart.Cart>(); // cart controller

    await account
        .login()
        .then((e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: const Text('Yay! Login success!')),
            );
          }
          // setState(() {
          categories.fetchAllCategories();
          inventory.initializeInventoryHiveBox();
          cart.clearCart(home: true);
          // });
          Get.back();
          if (account.isMobile.value) Get.back();
        })
        .catchError((e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error! ${e.toString()}')));
        });
  }

  // update product submission
  submitProduct({
    Product? product,
    required bool vat,
    required BuildContext context,
  }) async {
    controller_inventory.Inventory inventory =
        Get.find<controller_inventory.Inventory>(); // inventory controller
    if (product == null) {
      await inventory
          .addNewProduct(
            product: Product(
              id: -1,
              qty: int.parse(inventory.stock.value.text),
              stock: int.parse(inventory.stock.value.text),
              name: inventory.name.value.text,
              dealer: inventory.dealer.value.text,
              category: inventory.category.value.text,
              retailPrice: double.parse(inventory.landingPrice.value.text),
              mrp: double.parse(inventory.mrp.value.text),
              includeVat: vat,
              unitConversion: double.parse(
                inventory.bulkQty.value.text,
              ).toInt(),
              barcode: inventory.barcode.value.text,
              unit: inventory.unit.value.text,
              unitAmount: double.parse(inventory.unitAmount.value.text),
            ),
          )
          .then((e) {
            if (e) {
              inventory.clearFields();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: const Text('Yay! New item added!')),
              );

              Get.back();
            }
          });
    } else {
      Product tempProduct = product;
      tempProduct.id = product.id;
      tempProduct.qty = int.parse(inventory.stock.value.text);
      tempProduct.stock = int.parse(inventory.stock.value.text);
      tempProduct.name = inventory.name.value.text;
      tempProduct.barcode = inventory.barcode.value.text;
      tempProduct.dealer = inventory.dealer.value.text;
      tempProduct.category = inventory.category.value.text;
      tempProduct.unitConversion = int.parse(inventory.bulkQty.value.text);
      tempProduct.retailPrice = double.parse(inventory.landingPrice.value.text);
      tempProduct.mrp = double.parse(inventory.mrp.value.text);
      tempProduct.unit = inventory.unit.value.text;
      tempProduct.unitAmount = double.parse(inventory.unitAmount.value.text);
      tempProduct.includeVat = vat;

      await inventory
          .updateSalesProduct(product: tempProduct)
          .then((e) {
            inventory.clearFields();

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: const Text('Item updated!')));
            Get.back();
          })
          .catchError((e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error! ${e.toString()}')));
          });
    }
  }
}
