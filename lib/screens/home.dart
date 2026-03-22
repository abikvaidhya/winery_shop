import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:winery_shop/screens/dealer_list.dart';
import 'package:winery_shop/screens/expense.dart';
import 'package:winery_shop/screens/saving.dart';
import '../screens/components/category_tile.dart';
import '../screens/sales_order_report.dart';
import '../misc/enums.dart';
import '../screens/profit_loss_report.dart';
import '../screens/purchase_order.dart';
import '../screens/components/home_drawer.dart';
import '../screens/sales_order.dart';
import '../screens/components/products_tile.dart';
import '../controllers/account.dart' as controller_account;
import '../controllers/home.dart' as controller_home;
import '../controllers/categories.dart' as controller_category;
import '../controllers/inventory.dart' as controller_inventory;
import '../controllers/cart.dart' as controller_cart;
import '../misc/constants.dart';
import '../models/category.dart';
import 'components/category_chips.dart';
import 'inventory_report.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final searchKey = GlobalKey<FormState>();
  controller_home.Home home = Get.put(
    controller_home.Home(),
  ); // home controller
  controller_account.Account account =
      Get.find<controller_account.Account>(); // account controller
  controller_inventory.Inventory inventory = Get.put(
    controller_inventory.Inventory(),
    permanent: true,
  );
  controller_category.Categories categories = Get.put(
    controller_category.Categories(),
    permanent: true,
  );
  controller_cart.Cart cart = Get.put(controller_cart.Cart(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade100,
      appBar: (account.isMobile.value)
          ? AppBar(
              backgroundColor: Colors.brown.shade300,
              title: Text('Winery POS'),
              centerTitle: true,
              leading: (account.userRole.value.customer)
                  ? IconButton(
                      icon: Icon(CupertinoIcons.person_alt),
                      onPressed: () {
                        if (account.userRole.value.customer) {
                          loginPopUp();
                        } else {
                          accountPopUp();
                        }
                      },
                    )
                  : null,
              actions: [
                Obx(
                  () => (cart.cart.value.products.isNotEmpty)
                      ? GestureDetector(
                          onTap: () => Get.to(() => SalesOrder()),
                          child: Text(
                            'Cart Total: ${cart.cart.value.netTotal}',
                          ),
                        )
                      : SizedBox.shrink(),
                ),
                SizedBox(width: 15),
              ],
            )
          : null,
      drawer: (account.isMobile.value)
          ? (account.userRole.value.customer)
                ? null
                : SafeArea(
                    child: Obx(
                      () => Drawer(
                        child:
                            (account.userRole.value.customer ||
                                account.userRole.value.sales)
                            ? IconButton(
                                icon: Icon(CupertinoIcons.person_alt),
                                onPressed: () {
                                  if (account.userRole.value.customer) {
                                    loginPopUp();
                                  } else {
                                    accountPopUp();
                                  }
                                },
                              )
                            : HomeDrawer(),
                      ),
                    ),
                  )
          : null,
      body: Obx(
        () => Row(
          children: (account.isMobile.value)
              ? [
                  // inventory report
                  if (home.homeState.value == HomeState.inventoryReport)
                    Expanded(child: InventoryReport())
                  // profit loss report
                  else if (home.homeState.value == HomeState.analytics)
                    Expanded(child: ProfitLossReport())
                  else
                    Expanded(child: homeScaffold()),
                ]
              : [
                  Container(
                    color: Colors.brown.shade200,
                    width: 90,
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Obx(
                      () => Column(
                        children: [
                          Image.asset(logoNoBg),
                          if (!account.userRole.value.customer)
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  spacing: 20,
                                  children: [
                                    // POS
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            home.homeState(HomeState.home);
                                            inventory.filterList();
                                          },
                                          child: CircleAvatar(
                                            child: Icon(
                                              home.homeState.value ==
                                                      HomeState.home
                                                  ? CupertinoIcons.cart_fill
                                                  : CupertinoIcons.cart,
                                              fontWeight:
                                                  home.homeState.value ==
                                                      HomeState.home
                                                  ? FontWeight.w600
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'POS',
                                          style: TextStyle(
                                            fontWeight:
                                                home.homeState.value ==
                                                    HomeState.home
                                                ? FontWeight.w600
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // inventory
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () => home.homeState(
                                            HomeState.inventoryReport,
                                          ),
                                          child: CircleAvatar(
                                            child: Icon(
                                              home.homeState.value ==
                                                      HomeState.inventoryReport
                                                  ? CupertinoIcons.cube_box_fill
                                                  : CupertinoIcons.cube_box,
                                              fontWeight:
                                                  home.homeState.value ==
                                                      HomeState.inventoryReport
                                                  ? FontWeight.w600
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Stock',
                                          style: TextStyle(
                                            fontWeight:
                                                home.homeState.value ==
                                                    HomeState.inventoryReport
                                                ? FontWeight.w600
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // credit sales orders report
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            Get.to(
                                              () => SalesOrderReport(
                                                isCredit: true,
                                              ),
                                            );
                                          },
                                          child: CircleAvatar(
                                            child: Icon(CupertinoIcons.flag),
                                          ),
                                        ),
                                        Text('Credits'),
                                      ],
                                    ),

                                    // PODs sales orders report
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            Get.to(
                                              () => SalesOrderReport(
                                                isPods: true,
                                              ),
                                            );
                                          },
                                          child: CircleAvatar(
                                            child: Icon(CupertinoIcons.flame),
                                          ),
                                        ),
                                        Text('PODs'),
                                      ],
                                    ),

                                    // expenses
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () => home.homeState(
                                            HomeState.expenses,
                                          ),
                                          child: CircleAvatar(
                                            child: Icon(
                                              CupertinoIcons.add,
                                              fontWeight:
                                                  home.homeState.value ==
                                                      HomeState.expenses
                                                  ? FontWeight.w600
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Expenses',
                                          style: TextStyle(
                                            fontWeight:
                                                home.homeState.value ==
                                                    HomeState.expenses
                                                ? FontWeight.w600
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // savings
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () =>
                                              home.homeState(HomeState.savings),
                                          child: CircleAvatar(
                                            child: Icon(
                                              CupertinoIcons.money_dollar,
                                              fontWeight:
                                                  home.homeState.value ==
                                                      HomeState.savings
                                                  ? FontWeight.w600
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Savings',
                                          style: TextStyle(
                                            fontWeight:
                                                home.homeState.value ==
                                                    HomeState.savings
                                                ? FontWeight.w600
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // dealers
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () =>
                                              Get.to(() => DealerList()),
                                          child: CircleAvatar(
                                            child: Icon(
                                              CupertinoIcons.list_number,
                                            ),
                                          ),
                                        ),
                                        Text('Dealers'),
                                      ],
                                    ),

                                    // purchase orders
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () => home.homeState(
                                            HomeState.purchaseOrders,
                                          ),
                                          child: CircleAvatar(
                                            child: Icon(
                                              home.homeState.value ==
                                                      HomeState.purchaseOrders
                                                  ? CupertinoIcons
                                                        .purchased_circle_fill
                                                  : CupertinoIcons.purchased,
                                              fontWeight:
                                                  home.homeState.value ==
                                                      HomeState.purchaseOrders
                                                  ? FontWeight.w600
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Purchase\nOrders',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight:
                                                home.homeState.value ==
                                                    HomeState.purchaseOrders
                                                ? FontWeight.w600
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // profit/loss report
                                    Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () => home.homeState(
                                            HomeState.analytics,
                                          ),
                                          child: CircleAvatar(
                                            child: Icon(
                                              home.homeState.value ==
                                                      HomeState.analytics
                                                  ? CupertinoIcons
                                                        .chart_bar_fill
                                                  : CupertinoIcons.chart_bar,
                                              fontWeight:
                                                  home.homeState.value ==
                                                      HomeState.analytics
                                                  ? FontWeight.w600
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          'Analytics',
                                          style: TextStyle(
                                            fontWeight:
                                                home.homeState.value ==
                                                    HomeState.analytics
                                                ? FontWeight.w600
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          IconButton(
                            icon: Icon(CupertinoIcons.person_alt),
                            onPressed: () {
                              if (account.userRole.value.customer) {
                                loginPopUp();
                              } else {
                                accountPopUp();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  Expanded(
                    child: Obx(
                      () => Row(
                        children: [
                          // inventory report
                          if (home.homeState.value == HomeState.inventoryReport)
                            Expanded(child: InventoryReport())
                          // profit loss report
                          else if (home.homeState.value == HomeState.analytics)
                            Expanded(child: ProfitLossReport())
                          else if (home.homeState.value ==
                              HomeState.purchaseOrders)
                            // purchase order
                            Expanded(child: PurchaseOrder())
                          else if (home.homeState.value == HomeState.expenses)
                            Expanded(child: Expense())
                          else if (home.homeState.value == HomeState.savings)
                            Expanded(child: Saving())
                          // Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.creditSalesOrders)
                          //   Spacer()
                          // else if (home.homeState.value == HomeState.podHistory)
                          //   Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.podPurchaseOrders)
                          //   Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.snacksHistory)
                          //   Spacer()
                          // else if (home.homeState.value ==
                          //     HomeState.snacksPurchaseOrders)
                          //   Spacer()
                          // home
                          else
                            Expanded(child: homeScaffold()),
                        ],
                      ),
                    ),
                  ),
                ],
        ),
      ),
    );
  }

  Widget homeScaffold() {
    return Row(
      children: [
        // item section
        Expanded(
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            margin: EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                spacing: 20,
                children: [
                  // search bar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(40),
                          ),
                          child: Form(
                            key: searchKey,
                            child: TextFormField(
                              controller: inventory.searchController.value,
                              decoration: InputDecoration(
                                maintainHintSize: false,
                                labelText: 'Search',
                                labelStyle: TextStyle(
                                  fontStyle: FontStyle.italic,
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 15,
                                ),
                                border: InputBorder.none,
                                prefixIcon: Icon(Icons.search),
                                suffix: IconButton(
                                  onPressed: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    inventory.resetInventory();
                                  },
                                  icon: Icon(Icons.clear),
                                ),
                              ),
                              onFieldSubmitted: (v) {
                                if (v.trim().isNotEmpty) {
                                  inventory.fetchProducts();
                                } else {
                                  inventory.resetInventory();
                                }
                              },
                              onTap: inventory.resetInventory,
                              onTapOutside: (v) {
                                if (inventory.searchController.value.text
                                    .trim()
                                    .isNotEmpty) {
                                  inventory.fetchProducts();
                                } else {
                                  inventory.resetInventory();
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  (!account.userRole.value.customer)
                      ?
                        // products
                        Expanded(
                          child: Column(
                            children: [
                              // category chips
                              SizedBox(
                                height: 50,
                                child: ListView.separated(
                                  physics: AlwaysScrollableScrollPhysics(),
                                  scrollDirection: Axis.horizontal,
                                  shrinkWrap: true,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        Category i = categories.categories
                                            .where((cat) => cat.show)
                                            .toList()[index];

                                        return CategoryChips(category: i);
                                      },
                                  separatorBuilder:
                                      (BuildContext context, int index) {
                                        return SizedBox(width: 10);
                                      },
                                  itemCount: categories.categories
                                      .where((cat) => cat.show)
                                      .length,
                                ),
                              ),
                              Expanded(
                                child: Obx(
                                  () => ListView.builder(
                                    physics: AlwaysScrollableScrollPhysics(),
                                    itemCount: inventory.filteredList.length,
                                    shrinkWrap: true,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                          return ProductsTile(
                                            product:
                                                inventory.filteredList[index],
                                          );
                                        },
                                  ),
                                  // : SizedBox(),
                                ),
                              ),
                            ],
                          ),
                        )
                      :
                        // customer view
                        Expanded(
                          child: ListView.separated(
                            physics: AlwaysScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: categories.categories
                                .where((cat) => cat.show)
                                .toList()
                                .length,
                            itemBuilder: (BuildContext context, int index) {
                              var cat = categories.categories
                                  .where((cat) => cat.show)
                                  .toList()[index];
                              return CategoryTile(category: cat);
                            },
                            separatorBuilder:
                                (BuildContext context, int index) {
                                  return SizedBox(height: 10);
                                },
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),

        // current cart section
        if (!account.isMobile.value)
          Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            margin: EdgeInsets.fromLTRB(0, 10, 10, 10),
            child: Container(
              width: 400,
              padding: EdgeInsets.all(20),
              child: Column(
                spacing: 10,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          Icon(CupertinoIcons.shopping_cart),
                          Text(
                            'Current Cart',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),

                      if (cart.cart.value.products.isNotEmpty)
                        Text(
                          cart.cart.value.netTotal.toStringAsFixed(1),
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),

                  // current cart details
                  Expanded(
                    child: Obx(
                      () => cart.cart.value.products.isEmpty
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  CupertinoIcons.shopping_cart,
                                  color: Colors.grey.shade300,
                                  size: 50,
                                ),
                                Text(
                                  'No items yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            )
                          : ListView.separated(
                              itemCount: cart.cart.value.products.length,
                              physics: AlwaysScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemBuilder: (BuildContext context, int index) {
                                return ListTile(
                                  tileColor: Colors.brown.shade100,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 10,
                                  ),
                                  title: Text(
                                    cart
                                        .cart
                                        .value
                                        .products[index]
                                        .name
                                        .capitalizeFirst!,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${cart.cart.value.products[index].mrp.toStringAsFixed(1)} x ${cart.cart.value.products[index].qty}\nItem total: ${(cart.cart.value.products[index].mrp * cart.cart.value.products[index].qty).toStringAsFixed(1)}',
                                  ),
                                  leading: IconButton(
                                    onPressed: () => cart.removeItem(
                                      product: cart.cart.value.products[index],
                                    ),
                                    icon: Icon(Icons.delete),
                                  ),
                                  trailing: IconButton(
                                    onPressed: () => cart.updateCart(
                                      product: cart.cart.value.products[index],
                                      add: false,
                                    ),
                                    icon: Icon(Icons.remove_circle_outline),
                                  ),
                                  onTap: () => cart.updateCart(
                                    product: cart.cart.value.products[index],
                                  ),
                                );
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                    return SizedBox(height: 20);
                                  },
                            ),
                    ),
                  ),
                  Obx(
                    () => (cart.cart.value.products.isNotEmpty)
                        ? ElevatedButton(
                            onPressed: () => Get.to(() => SalesOrder()),
                            child: Text('Cart'),
                          )
                        : SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  loginPopUp() {
    Get.defaultDialog(
      title: "",
      barrierDismissible: true,
      radius: 20,
      contentPadding: EdgeInsets.all(20),
      confirm: Obx(
        () => GestureDetector(
          onTap: submitLogin,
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
                decoration: const InputDecoration(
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
                  decoration: InputDecoration(
                    suffix: GestureDetector(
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
                  onSubmitted: (value) => submitLogin(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  accountPopUp() {
    Get.defaultDialog(
      title: "EDIT ACCOUNT",
      barrierDismissible: true,
      radius: 20,
      contentPadding: EdgeInsets.all(20),

      confirm: GestureDetector(
        onTap: () {
          account.logout();
          setState(() {
            categories.fetchAllCategories();
            inventory.initializeInventoryHiveBox();
            cart.clearCart(home: true);
            account.userId.value.clear();
            account.password.value.clear();
          });
          Get.back();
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

  submitLogin() async {
    await account
        .login()
        .then((e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: const Text('Yay! Login success!')),
            );
          }
          setState(() {
            categories.fetchAllCategories();
            inventory.initializeInventoryHiveBox();
            cart.clearCart(home: true);
          });
          Get.back();
        })
        .catchError((e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error! ${e.toString()}')));
        });
  }
}
