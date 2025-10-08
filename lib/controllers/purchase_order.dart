import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart' as product_model;
import '../misc/dependencies.dart';
import '../models/product.dart';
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
  RxBool loading = true.obs, processing = false.obs;
  Rx<model_purchase_order.PurchaseOrder> expense =
      model_purchase_order.PurchaseOrder(
        netTotal: 0.0.obs,
        grossTotal: 0.0.obs,
        discount: 0.0.obs,
        discountAmount: 0.0.obs,
        vat: 0.0.obs,
        roundOff: 0.0.obs,
        billNumber: ''.obs,
        dealer: ''.obs,
        items: <Product>[].obs,
        cheque: ''.obs,
      ).obs;

  Future<bool> postSummary() async {
    processing(true);
    try {
      expense.value.billNumber(bill.value.text);
      expense.value.grossTotal(double.parse(grossTotal.value.text));
      expense.value.discount(double.parse(totalDiscount.value.text));
      expense.value.discountAmount(
        double.parse(totalDiscountAmount.value.text),
      );
      expense.value.roundOff(double.parse(roundOff.value.text));
      expense.value.netTotal(double.parse(netTotal.value.text));

      for (var item in expense.value.items) {
        await updateItem(product: item);
      }

      await sb.supabase.client
          .from('order_summary')
          .insert(model_purchase_order.purchaseOrderToJson(expense.value))
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error placing order summary: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }

  calculateSummary() {
    grossTotal.value.clear();
    double temp = 0.0;

    for (var e in expense.value.items) {
      temp += e.retailPrice;
    }

    grossTotal.value.text = temp.toStringAsFixed(2);

    vatAmount.value.text = (temp * (13 / 100)).toStringAsFixed(2);
    double vatAddedTotal = temp + (temp * (13 / 100));

    totalDiscountAmount.value.text =
        (vatAddedTotal * ((double.parse(totalDiscount.value.text) / 100)))
            .toStringAsFixed(2);
    double discountedTotal =
        vatAddedTotal - double.parse(totalDiscountAmount.value.text);

    netTotal.value.text = discountedTotal.toStringAsFixed(2);
  }

  Future<bool> addNewItem({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from('products')
          .insert(productToJson(product))
          .then((val) {
            debugPrint('>> product added successfully!');
            return true;
          })
          .catchError((e) => throw e);
    } catch (e) {
      debugPrint('>> error adding product: ${e.toString()}');
    } finally {
      processing(false);
    }

    return false;
  }

  Future<bool> updateItem({required Product product}) async {
    processing(true);
    try {
      await sb.supabase.client
          .from('products')
          .update({
            'name': product.name.toString(),
            'retail': product.retailPrice.toString(),
            'mrp': product.mrp.toString(),
            'type': product.category.toString(),
            'dealer': product.dealer.toString(),
            'stock': product.stock.toString(),
          })
          .eq('id', product.id)
          .catchError((e) => throw e);
      debugPrint('>> updated successfully!');
    } catch (e) {
      debugPrint('>> error updating product: ${e.toString()}');
      rethrow;
    } finally {
      processing(false);
    }
    return true;
  }
}
