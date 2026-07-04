import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:winery_shop/models/chart_data.dart';
import '../misc/constants.dart';
import '../misc/enums.dart';
import '../misc/time_conversion.dart';
import '../models/cart.dart';
import '../misc/dependencies.dart';
import '../misc/constants.dart' as constants;
import '../models/product.dart' as product_model;
import '../models/sales_order.dart' as sales_order_model;

class SalesOrder extends GetxController {
  SB sb = SB.instance; // supabase instance
  Box<product_model.Product> productBox = Hive.box(
    products,
  ); // hive box to retrieve product from box
  Rx<DateTimeRange> selectedDateRange = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month),
    end: DateTime.now(),
  ).obs;

  RxBool loading = false.obs, processing = false.obs, dateSelected = false.obs;

  final RxList<sales_order_model.SalesOrder> _salesOrders =
      <sales_order_model.SalesOrder>[].obs;
  RxList<sales_order_model.SalesOrder> filteredSalesOrders =
      <sales_order_model.SalesOrder>[].obs;
  RxList orderTypeList = [].obs, paymentTypeList = [].obs;

  RxMap<String, double> salesOrderItems =
      <String, double>{}.obs; // items in sales order summary
  RxList<ChartData> salesOrderItemChartData = <ChartData>[].obs;

  RxDouble grossSales =
          0.0.obs, // total gross amount
      netSales =
          0.0.obs, // total net amount
      netProfit = 0.0.obs; // total profit

  RxInt totalItems =
          0.obs, // total of all items, not their quantity
      totalQuantity = 0.obs; // sum of total quantity of each items sold

  Rx<TextEditingController> discountPerc = TextEditingController(
        text: '0.0',
      ).obs,
      discountAmount = TextEditingController(text: '0.0').obs,
      remarksController = TextEditingController().obs,
      typeController = TextEditingController(text: 'store').obs,
      customerName =
          TextEditingController().obs, // for customer details
      customerContact = TextEditingController().obs; // for customer details
  final customerFormKey = GlobalKey<FormState>();

  Rx<Remarks> payment = Remarks.cash.obs;
  Rx<Remarks?> selectedPayment = null.obs;
  Rx<Type> type = Type.store.obs;
  Rx<Type?> selectedType = null.obs;
  Rx<Credits?> selectedCredit = Credits.pending.obs;

  // get sales orders
  fetchSummary({
    bool isPods = false,
    bool isSnacks = false,
    bool showAll = false,
    bool isCredit = false,
  }) async {
    loading(true);
    _salesOrders.clear();
    filteredSalesOrders.clear();

    try {
      // fetch all data
      if (showAll) {
        dateSelected(false);
        await sb.supabase.client
            .from(
              (isPods)
                  ? constants.salesOrdersPods
                  : (isSnacks)
                  ? constants.salesOrdersSnacks
                  // : (isCredit)
                  // ? constants.creditSalesOrders
                  : constants.salesOrders,
            )
            .select()
            .order('created_at', ascending: false)
            .then((val) {
              _salesOrders(
                val
                    .map((e) => sales_order_model.SalesOrder.fromJson(e))
                    .toList(),
              );
            })
            .catchError((e) => throw e);
      }
      // for credit
      else if (isCredit) {
        await sb.supabase.client
            .from(constants.creditSalesOrders)
            .select()
            .order('created_at', ascending: false)
            .then((val) {
              _salesOrders(
                val
                    .map((e) => sales_order_model.SalesOrder.fromJson(e))
                    .toList(),
              );
            })
            .catchError((e) => throw e);
      }
      // non-credit sales report
      else if (dateSelected.value) {
        await sb.supabase.client
            .from(
              (isPods)
                  ? constants.salesOrdersPods
                  : (isSnacks)
                  ? constants.salesOrdersSnacks
                  // : (isCredit)
                  // ? constants.creditSalesOrders
                  : constants.salesOrders,
            )
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(selectedDateRange.value.start.toString()),
            )
            .lte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.end.add(Duration(days: 1)).toString(),
              ),
            )
            .order('created_at', ascending: false)
            .then((val) {
              debugPrint('>> fetch result !!');
              _salesOrders(
                val
                    .map((e) => sales_order_model.SalesOrder.fromJson(e))
                    .toList(),
              );
            })
            .catchError((e) => throw e);
      }
      // fetch initial sales report
      else {
        await sb.supabase.client
            .from(
              (isPods)
                  ? constants.salesOrdersPods
                  : (isSnacks)
                  ? constants.salesOrdersSnacks
                  // : (isCredit)
                  // ? constants.creditSalesOrders
                  : constants.salesOrders,
            )
            .select()
            .gte(
              'created_at',
              nepaliToUtcString(
                selectedDateRange.value.start.toString(),
              ).split('T')[0],
            )
            .order('created_at', ascending: false)
            .then((val) {
              _salesOrders(
                val
                    .map((e) => sales_order_model.SalesOrder.fromJson(e))
                    .toList(),
              );
            })
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error getting sales orders: ${e.toString()}');
      rethrow;
    } finally {
      loading(false);
      if (_salesOrders.isNotEmpty) {
        filteredSalesOrders(_salesOrders);
        createSummary();
        createRemarkAndTypeList();
        generateGraphData();
        if (isCredit) {
          filterSalesOrders(isCredit: true);
        }
      }
    }
    return true;
  }

  // generate remarks and order type list
  createRemarkAndTypeList() {
    paymentTypeList.clear();
    orderTypeList.clear();

    List tempRemarks = [], tempTypes = [];
    for (var order in _salesOrders) {
      tempRemarks.add(
        sales_order_model
            .getRemark(order.remarks.toString())
            .name
            .toString()
            .trim(),
      );
      tempTypes.add(
        sales_order_model.getType(order.type.toString()).name.toString().trim(),
      );
    }
    tempRemarks.toSet();
    tempTypes.toSet();

    paymentTypeList(tempRemarks.toSet().toList()); // remove duplicate values
    orderTypeList(tempTypes.toSet().toList()); // remove duplicate values

    debugPrint('>> remarks list count: ${paymentTypeList.length}');
    debugPrint('>> type list count: ${orderTypeList.length}');
  }

  // generate summary for order
  createSummary() {
    grossSales(0.0);
    netSales(0.0);

    netProfit(0.0);

    totalItems(0);
    totalQuantity(0);

    for (var o in filteredSalesOrders) {
      grossSales.value += o.grossTotal;
      netSales.value += o.netTotal;

      totalItems.value += o.products.keys.length;

      for (var i in o.products.keys) {
        totalQuantity.value += o.products[i] ?? 1;
      }
    }

    netProfit(netSales.value - grossSales.value);

    debugPrint('>> Sales Order Summary:');
    debugPrint('>> total orders: ${filteredSalesOrders.length}');
    debugPrint('>> filtered orders: ${_salesOrders.length}');
    debugPrint('>> total items: ${totalItems.value}');
    debugPrint('>> total quantity: ${totalQuantity.value}');
    debugPrint('>> gross total: ${grossSales.value}');
    debugPrint('>> net total: ${netSales.value}');
    debugPrint('>> profit: ${netProfit.value}');
  }

  // generate graph section data
  generateGraphData() {
    salesOrderItems.clear();
    salesOrderItemChartData.clear();

    for (var salesOrder in filteredSalesOrders) {
      for (var product in salesOrder.products.keys) {
        if (salesOrderItems[product] == null) {
          salesOrderItems[product] = double.parse(
            (salesOrder.products[product] ?? 0).toString(),
          );
        } else {
          salesOrderItems[product] =
              salesOrderItems[product]! + (salesOrder.products[product] ?? 0);
        }
      }
    }

    if (salesOrderItems.isNotEmpty) {
      for (var key in salesOrderItems.keys) {
        double rate = 0.0;
        int qty = int.parse(salesOrderItems[key]!.round().toString());

        try {
          product_model.Product item = productBox.values.firstWhere(
            (p) => p.name.toString().isCaseInsensitiveContainsAny(key),
          );
          rate = item.mrp;
        } catch (e) {
          debugPrint('>> error retrieving item price: $e');
        }

        salesOrderItemChartData.add(
          ChartData(name: key, qty: qty, rate: rate, price: rate * qty),
        );
      }
    }
  }

  // filter sales order list
  filterSalesOrders({bool remove = false, bool isCredit = false}) {
    List<sales_order_model.SalesOrder> tempList = [];
    loading(true);

    // reset filters
    if (remove) {
      debugPrint('>> removing filters for sales order list');
      tempList = _salesOrders;
    }
    // filter credit sales order list
    else if (isCredit) {
      debugPrint('>> filtering credit list');
      tempList = _salesOrders
          .where((e) => selectedCredit.value == Credits.paid ? e.paid : !e.paid)
          .toList();
    }
    // filter normal sales order
    else if (selectedPayment.value != null) {
      debugPrint('>> filtering with payment type');
      Remarks temp = selectedPayment.value ?? Remarks.others;

      // filter for non-other remarked sales orders
      if (temp != Remarks.cash &&
          temp != Remarks.fonepay &&
          temp != Remarks.credit) {
        tempList = _salesOrders
            .where(
              (e) =>
                  (e.remarks != Remarks.cash.name &&
                  e.remarks != Remarks.fonepay.name &&
                  e.remarks != Remarks.credit.name),
            )
            .toList();
      }
      // filter for other remarked sales orders
      else {
        debugPrint('>> filtering others remarked sales orders');
        tempList = _salesOrders.where((e) => e.remarks == temp.name).toList();
      }
    }

    // filter according to sales order location
    if (selectedType.value != null) {
      filteredSalesOrders.value = tempList
          .where((e) => e.type == selectedType.value!.name)
          .toList();
    } else {
      filteredSalesOrders.value = tempList;
    }

    filteredSalesOrders.refresh();
    loading(false);

    createSummary();
  }

  // post sales order as credit
  Future<bool> createCreditOrder({
    required Cart cart,
    required String custDetail,
    bool isCustomer = false,
  }) async {
    processing(true);
    try {
      Map<String, int> products = {}; // credit products

      for (var product in cart.products) {
        products[product.name] = product.qty;
      }

      // credit products
      if (products.isNotEmpty) {
        sales_order_model.SalesOrder order = sales_order_model.SalesOrder(
          id: -1,
          products: products,
          grossTotal:
              (cart.grossTotal.value) + (0.13 * (cart.grossTotal.value)),
          total: cart.total.value,
          discount: 0.0,
          netTotal: (cart.total.value),
          remarks: isCustomer
              ? Remarks.customer.name.toString()
              : Remarks.credit.name.toString(),
          type: typeController.value.text,
          userId: isCustomer ? null : sb.supabase.client.auth.currentUser!.id,
          createdAt: DateTime.now(),
        );

        Map<String, dynamic> creditSalesOrders = sales_order_model.orderToJson(
          order,
        );

        creditSalesOrders.addAll({'customer_detail': custDetail});

        if (isCustomer) {
          creditSalesOrders.addAll({
            'customer_contact': customerContact.value.text,
          });
        }

        // post credit sales order or customer order
        await sb.supabase.client
            .from(
              isCustomer
                  ? constants.customerSalesOrders
                  : constants.creditSalesOrders,
            )
            .insert(creditSalesOrders)
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error placing credit order: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    updateStock(cart: cart);
    return true;
  }

  // post sales order
  Future<bool> confirmOrder({
    required Cart cart,
    bool isCreditClearance = false,
  }) async {
    processing(true);
    try {
      double grossWo = 0.0, netWo = 0.0, discountWo = 0.0; // wo summary
      double grossPods = 0.0, netPods = 0.0, discountPods = 0.0; // pods summary
      double grossSnacks = 0.0,
          netSnacks = 0.0,
          discountSnacks = 0.0; // snacks summary

      Map<String, int> products = {}; // normal products
      Map<String, int> productsWo = {}; // products without
      Map<String, int> pods = {}; // pods
      Map<String, int> snacks = {}; // snacks

      for (var product in cart.products) {
        // snacks section
        if (product.category.toLowerCase() == 'snacks') {
          snacks[product.name] = product.qty;
          grossSnacks += product.qty * product.retailPrice;
          netSnacks += product.qty * product.mrp;
        }
        // pods section
        else if (product.category.toLowerCase() == 'pods') {
          pods[product.name] = product.qty;
          grossPods += product.qty * product.retailPrice;
          netPods += product.qty * product.mrp;
        }
        // normal products
        else if (!product.includeVat) {
          productsWo[product.name] = product.qty;
          grossWo += product.qty * product.retailPrice;
          netWo += product.qty * product.mrp;
        } else {
          products[product.name] = product.qty;
        }
      }

      discountWo =
          ((double.parse(discountPerc.value.text) / 100) *
          netWo); // Wo discount value
      discountPods =
          ((double.parse(discountPerc.value.text) / 100) *
          netPods); // pod discount value
      discountSnacks =
          ((double.parse(discountPerc.value.text) / 100) *
          netPods); // snacks discount value

      // normal products
      if (products.isNotEmpty) {
        sales_order_model.SalesOrder order = sales_order_model.SalesOrder(
          id: -1,
          products: products,
          grossTotal:
              (cart.grossTotal.value - (grossPods + grossSnacks + grossWo)) +
              (0.13 *
                  (cart.grossTotal.value -
                      (grossPods + grossSnacks + grossWo))),
          total: cart.total.value - (netPods + netSnacks + netWo),
          discount: cart.discount.value,
          // discount perc
          netTotal:
              (cart.total.value - (netPods + netSnacks + netWo)) -
              (cart.discountAmount.value -
                  (discountPods + discountSnacks + discountWo)),
          remarks: (payment.value == Remarks.others)
              ? remarksController.value.text
              : payment.value.name,
          type: typeController.value.text,
          userId: sb.supabase.client.auth.currentUser!.id,
          createdAt: DateTime.now(),
        );

        // post normal order
        await sb.supabase.client
            .from(constants.salesOrders)
            .insert(sales_order_model.orderToJson(order))
            .catchError((e) => throw e);
      }

      // wo normal products
      if (productsWo.isNotEmpty) {
        sales_order_model.SalesOrder order = sales_order_model.SalesOrder(
          id: -1,
          products: productsWo,
          grossTotal: grossWo,
          total: netWo,
          discount: cart.discount.value,
          // discount perc
          netTotal: netWo,
          remarks: (payment.value == Remarks.others)
              ? remarksController.value.text
              : payment.value.name,
          type: typeController.value.text,
          userId: sb.supabase.client.auth.currentUser!.id,
          createdAt: DateTime.now(),
        );

        // post wo order
        await sb.supabase.client
            .from(constants.salesOrdersWo)
            .insert(sales_order_model.orderToJson(order))
            .catchError((e) => throw e);
      }

      // PODs
      if (pods.isNotEmpty) {
        sales_order_model.SalesOrder order = sales_order_model.SalesOrder(
          id: -1,
          products: pods,
          grossTotal: grossPods,
          total: netPods,
          discount: cart.discount.value,
          // discount perc
          netTotal: netPods - discountPods,
          remarks: (payment.value == Remarks.others)
              ? remarksController.value.text
              : payment.value.name,
          type: typeController.value.text,
          userId: sb.supabase.client.auth.currentUser!.id,
          createdAt: DateTime.now(),
        );

        // post PODs order
        await sb.supabase.client
            .from(constants.salesOrdersPods)
            .insert(sales_order_model.orderToJson(order))
            .catchError((e) => throw e);
      }

      // snacks
      if (snacks.isNotEmpty) {
        sales_order_model.SalesOrder order = sales_order_model.SalesOrder(
          id: -1,
          products: snacks,
          grossTotal: grossSnacks,
          total: netSnacks,
          discount: cart.discount.value,
          // discount perc
          netTotal: netSnacks - discountSnacks,
          remarks: (payment.value == Remarks.others)
              ? remarksController.value.text
              : payment.value.name,
          type: typeController.value.text,
          userId: sb.supabase.client.auth.currentUser!.id,
          createdAt: DateTime.now(),
        );

        // post snacks order
        await sb.supabase.client
            .from(constants.salesOrdersSnacks)
            .insert(sales_order_model.orderToJson(order))
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error placing order: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    if (!isCreditClearance) {
      updateStock(cart: cart);
    }
    return true;
  }

  // update each item stock in inventory
  updateStock({required Cart cart}) async {
    debugPrint('>> updating stock quantity');

    for (var item in cart.products) {
      debugPrint(
        '>> updating for ${item.name}: ${item.stock} - ${item.qty} = ${item.stock - item.qty}',
      );
      await sb.supabase.client
          .from(constants.products)
          .update({'stock': (item.stock - item.qty).toString()})
          .eq('id', item.id);
    }
  }
}
