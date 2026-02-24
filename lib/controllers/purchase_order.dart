import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../misc/constants.dart' as constants;
import '../misc/time_conversion.dart';
import '../models/product.dart' as product_model;
import '../misc/dependencies.dart';
import '../models/purchase_order.dart' as model_purchase_order;

class PurchaseOrder extends GetxController {
  SB sb = SB.instance;
  RxList<product_model.Product> products = <product_model.Product>[].obs;
  Rx<TextEditingController> bill = TextEditingController().obs,
      cheque = TextEditingController().obs,
      grossTotal = TextEditingController().obs,
      totalDiscount = TextEditingController(text: '0.0').obs,
      totalDiscountAmount = TextEditingController(text: '0.0').obs,
      roundOff = TextEditingController(text: '0.0').obs,
      vatAmount = TextEditingController(text: '0.0').obs,
      netTotal = TextEditingController().obs;
  RxBool loading = true.obs, processing = false.obs, dateSelected = false.obs;
  RxList<model_purchase_order.PurchaseOrder> filteredPurchaseOrders =
          <model_purchase_order.PurchaseOrder>[].obs,
      allPurchaseOrders = <model_purchase_order.PurchaseOrder>[].obs;
  RxList vendorList = [].obs;
  RxString selectedVendor = ''.obs;
  Rx<model_purchase_order.PurchaseOrder> purchaseOrder =
      model_purchase_order.PurchaseOrder(
        netTotal: 0.0,
        grossTotal: 0.0,
        discount: 0.0,
        discountAmount: 0.0,
        vat: 0.0,
        roundOff: 0.0,
        billNumber: '',
        dealer: '',
        items: <model_purchase_order.PurchaseOrderProduct>[],
        cheque: '',
        createdAt: DateTime.now(),
        paid: false,
        paymentDate: DateTime.now(),
        chequed: false,
      ).obs;
  Rx<DateTimeRange> selectedDateRange = DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month),
    end: DateTime.now(),
  ).obs;
  RxDouble netOut =
          0.0.obs, // total net amount
      netTotalSummary = 0.0.obs,
      grossTotalSummary = 0.0.obs,
      discTotalSummary = 0.0.obs;
  RxInt totalItems =
          0.obs, // total of all items, not their quantity
      totalQuantity = 0.obs; // sum of total quantity of each items sold

  // get report for purchase orders
  Future<bool> fetchSummary({
    bool isPods = false,
    bool isSnacks = false,
    bool isLamachour = false,
    bool showAll = false,
    String? dealer,
  }) async {
    loading(true);
    grossTotalSummary(0.0);
    discTotalSummary(0.0);
    netTotalSummary(0.0);
    vendorList.clear();
    selectedVendor('');

    allPurchaseOrders.clear();
    filteredPurchaseOrders.clear();

    try {
      if (dealer == null) {
        // showing all
        if (showAll) {
          await sb.supabase.client
              .from(
                (isPods)
                    ? constants.purchaseOrdersPods
                    : (isSnacks)
                    ? constants.purchaseOrdersSnacks
                    // : (isLamachour)
                    // ? constants.purchaseOrdersLamachour
                    : constants.purchaseOrders,
              )
              .select()
              .order('created_at', ascending: false)
              .then((val) {
                allPurchaseOrders(
                  val
                      .map(
                        (e) => model_purchase_order.PurchaseOrder.fromJson(e),
                      )
                      .toList(),
                );
              })
              .catchError((e) => throw e);
        }
        // date is selected
        else if (dateSelected.value) {
          await sb.supabase.client
              .from(
                (isPods)
                    ? constants.purchaseOrdersPods
                    : (isSnacks)
                    ? constants.purchaseOrdersSnacks
                    // : (isLamachour)
                    // ? constants.purchaseOrdersLamachour
                    : constants.purchaseOrders,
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
                allPurchaseOrders(
                  val
                      .map(
                        (e) => model_purchase_order.PurchaseOrder.fromJson(e),
                      )
                      .toList(),
                );
              })
              .catchError((e) => throw e);
        }
        // initial purchase orders
        else {
          await sb.supabase.client
              .from(
                (isPods)
                    ? constants.purchaseOrdersPods
                    : (isSnacks)
                    ? constants.purchaseOrdersSnacks
                    // : (isLamachour)
                    // ? constants.purchaseOrdersLamachour
                    : constants.purchaseOrders,
              )
              .select()
              .gte(
                'created_at',
                nepaliToUtcString(
                  DateTime(
                    DateTime.now().year,
                    DateTime.now().month,
                  ).toString(),
                ).split('T')[0],
              )
              .order('created_at', ascending: false)
              .then((val) {
                // debugPrint('>> here\n$val');
                allPurchaseOrders(
                  val
                      .map(
                        (e) => model_purchase_order.PurchaseOrder.fromJson(e),
                      )
                      .toList(),
                );
              })
              .catchError((e) => throw e);
        }
      }
      // dealer wise report
      else {
        await sb.supabase.client
            .from(
              // (isPods)
              //     ? constants.purchaseOrdersPods
              //     : (isSnacks)
              //     ? constants.purchaseOrdersSnacks
              //     : (isLamachour)
              //     ? constants.purchaseOrdersLamachour
              //     :
              constants.purchaseOrders,
            )
            .select()
            .ilike('dealer', dealer)
            .order('created_at', ascending: false)
            .then((val) {
              allPurchaseOrders(
                val
                    .map((e) => model_purchase_order.PurchaseOrder.fromJson(e))
                    .toList(),
              );
            })
            .catchError((e) => throw e);
      }
    } catch (e) {
      debugPrint('>> error getting purchase orders: ${e.toString()}');
    } finally {
      loading(false);
    }

    debugPrint('>> purchase order list: ${allPurchaseOrders.length}');

    if (allPurchaseOrders.isNotEmpty) {
      filteredPurchaseOrders.value = allPurchaseOrders;

      for (var e in filteredPurchaseOrders) {
        grossTotalSummary.value += e.grossTotal;
        discTotalSummary.value += e.discountAmount;
        netTotalSummary.value += e.netTotal;
      }

      generateSummary();
      generateVendorMap();
    }
    return true;
  }

  // create dealers list from purchase order
  generateVendorMap() {
    List temp = [];
    vendorList.clear();

    for (var order in filteredPurchaseOrders) {
      temp.add(order.dealer);
    }

    vendorList(temp.toSet().toList());

    debugPrint('>> ${vendorList.length} vendor(s) found.');
  }

  // filter purchase order through vendor
  filterPurchaseOrderList({bool add = false}) {
    // filteredPurchaseOrders.clear();

    debugPrint('>> selected vendor: ${selectedVendor.value} $add');
    debugPrint('>> order count ${allPurchaseOrders.length}');

    if (!add) {
      filteredPurchaseOrders(allPurchaseOrders);
      selectedVendor('');
    } else {
      for (var e in allPurchaseOrders) {
        debugPrint('>> ${e.dealer == selectedVendor.value}');
      }
      filteredPurchaseOrders.value = allPurchaseOrders
          .where(
            (po) =>
                po.dealer.toLowerCase() == selectedVendor.value.toLowerCase(),
          )
          .toList();
    }

    filteredPurchaseOrders.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    // debugPrint('>> filtered list: ${filteredPurchaseOrders.length}');

    generateSummary();
  }

  // generate report summary
  generateSummary() {
    netOut(0.0);

    totalItems(0);
    totalQuantity(0);

    for (var o in filteredPurchaseOrders) {
      netOut.value += o.netTotal;

      totalItems.value += o.items.length;

      for (var i in o.items) {
        totalQuantity.value += i.qty.value;
      }
    }

    debugPrint('>> Purchase Order Summary:');
    debugPrint('>> total orders: ${filteredPurchaseOrders.length}');
    debugPrint('>> total items: ${totalItems.value}');
    debugPrint('>> total quantity: ${totalQuantity.value}');
    debugPrint('>> net total: ${netOut.value}');

    netTotal.value.text = netTotalSummary.value.toStringAsFixed(2);
  }

  // post purchase order
  Future<bool> postSummary({
    bool isPod = false,
    bool isSnacks = false,
    bool isLamachour = false,
    bool isReturn = false,
  }) async {
    processing(true);
    try {
      purchaseOrder.value.billNumber = isReturn
          ? '${nepaliToUtcString(DateTime.now().toString())}-WineryStore'
          : isLamachour
          ? '${nepaliToUtcString(DateTime.now().toString())}--LC'
          : bill.value.text;
      purchaseOrder.value.cheque = isLamachour || isReturn
          ? 'credit'
          : cheque.value.text;
      purchaseOrder.value.grossTotal = (double.parse(grossTotal.value.text));
      purchaseOrder.value.discount = isLamachour || isReturn
          ? 0.0
          : (double.parse(totalDiscount.value.text));
      purchaseOrder.value.discountAmount = isLamachour || isReturn
          ? 0.0
          : double.parse(totalDiscountAmount.value.text);
      purchaseOrder.value.vat = isLamachour || isReturn
          ? 0.0
          : (double.parse(vatAmount.value.text));
      purchaseOrder.value.roundOff = isLamachour || isReturn
          ? 0.0
          : (double.parse(roundOff.value.text));
      purchaseOrder.value.netTotal = (double.parse(netTotal.value.text));

      if (!isLamachour) {
        for (var product in purchaseOrder.value.items) {
          await updatePurchaseProduct(product: product);
        }
      } else {
        purchaseOrder.value.dealer = 'Winery Shop';
      }

      await sb.supabase.client
          .from(
            isReturn
                ? constants.purchaseReturn
                : (isPod)
                ? constants.purchaseOrdersPods
                : (isSnacks)
                ? constants.purchaseOrdersSnacks
                : (isLamachour)
                ? constants.purchaseOrdersLamachour
                : constants.purchaseOrders,
          )
          .insert(
            isReturn
                ? model_purchase_order.purchaseOrderReturnToJson(
                    purchaseOrder.value,
                  )
                : (isPod)
                ? model_purchase_order.podPurchaseOrderToJson(
                    purchaseOrder.value,
                  )
                : (isSnacks)
                ? model_purchase_order.snacksPurchaseOrderToJson(
                    purchaseOrder.value,
                  )
                : model_purchase_order.purchaseOrderToJson(purchaseOrder.value),
          )
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error placing order summary: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }

  updatePurchaseOrderStatus({required bool status}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from(constants.purchaseOrders)
          .update({'chequed': status})
          .eq('bill_number', purchaseOrder.value.billNumber)
          .catchError((e) => throw e);
      purchaseOrder.value.chequed = status;
    } catch (e) {
      debugPrint('>> error updating purchase order status: $e');
      rethrow;
    } finally {
      processing(false);
      purchaseOrder.refresh();
    }
  }

  // calculate summary for purchase order
  calculateSummary({required wo}) {
    grossTotal.value.clear();
    double temp = 0.0;
    totalItems(0);
    totalQuantity(0);

    for (var e in purchaseOrder.value.items) {
      temp += (e.rate.value * e.qty.value);
    }

    grossTotal.value.text = temp.toStringAsFixed(2);

    double discountedTotal =
        temp - double.parse(totalDiscountAmount.value.text);

    vatAmount.value.text = (wo)
        ? (0).toStringAsFixed(2)
        : (discountedTotal * (13 / 100)).toStringAsFixed(2);
    double vatAddedTotal =
        discountedTotal + ((wo) ? (0) : (discountedTotal * (13 / 100)));

    netTotal.value.text =
        (vatAddedTotal - (double.tryParse(roundOff.value.text) ?? 0))
            .toStringAsFixed(2);

    totalItems.value += purchaseOrder.value.items.length;
    for (var o in purchaseOrder.value.items) {
      totalQuantity.value += o.qty.value;
    }
  }

  // update item in purchase order
  Future<bool> updatePurchaseProduct({
    required model_purchase_order.PurchaseOrderProduct product,
    bool isReturn = false,
  }) async {
    Box<product_model.Product> productBox = Hive.box(
      constants.products,
    ); // hive box local storage for product list

    processing(true);
    try {
      await sb.supabase.client
          .from((constants.products))
          .update({
            'retail': product.rate.toString(),
            'stock':
                (isReturn
                        ? product.qty.value - product.stock.value
                        : product.qty.value + product.stock.value)
                    .toString(),
          })
          .eq('name', product.name)
          .catchError((e) => throw e);

      int boxProductIndex = productBox.values.toList().indexWhere(
        (e) => e.name == product.name.value,
      );
      int boxProductKey = productBox.keyAt(boxProductIndex);

      productBox.putAt(
        boxProductKey,
        productBox.values.toList()[boxProductIndex],
      );

      debugPrint('>> updated successfully!');
    } catch (e) {
      debugPrint(
        '>> error updating product for purchase order: ${e.toString()}',
      );
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }
}
