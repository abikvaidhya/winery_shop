import 'package:get/get.dart';
import '../models/roles.dart' as model_roles;

class RolesBasedPermissions extends GetxController {
  model_roles.Roles roles = model_roles.Roles(
    view_items_only: false,
    place_order: false,
    delivery_only: false,
    sales_order: false,
    sales_history: false,
    purchase_order: false,
    purchase_history: false,
    credit: false,
    credit_history: false,
    savings: false,
    savings_report: false,
    expenses: false,
    expenses_report: false,
    inventory: false,
    inventory_report: false,
    pods_sales_order: false,
    pods_sales_history: false,
    pods_purchase_order: false,
    pods_purchase_history: false,
    snacks_sales_order: false,
    snacks_sales_history: false,
    snacks_purchase_order: false,
    snacks_purchase_history: false,
    debit_note: false,
    debit_note_history: false,
    inventory_add: false,
    inventory_update: false,
    inventory_delete: false,
    dealer_add: false,
    dealer_update: false,
    dealer_delete: false,
    purchase_add: false,
    purchase_update: false,
    purchase_delete: false,
    credit_add: false,
    credit_update: false,
    credit_delete: false,
    debit_note_add: false,
    debit_note_update: false,
    debit_note_delete: false,
  );

  setRoles(){

  }
}
