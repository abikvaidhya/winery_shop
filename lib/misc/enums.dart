enum Filter {
  stockAsc,
  stockDesc,
  mrpAsc,
  mrpDesc,
  retailAsc,
  retailDesc,
  nameAsc,
  nameDesc,
}

enum Remarks { cash, fonepay, credit, customer, others }

enum Type { store, lc, delivery }

enum Credits { paid, pending }

enum HomeState {
  home,
  pos,
  inventoryReport,
  history,
  dealers,
  expenses,
  expenseReport,
  savings,
  savingReport,
  salesOrders,
  creditSalesOrders,
  purchaseOrders,
  analytics,
  podHistory,
  podPurchaseOrders,
  snacksHistory,
  snacksPurchaseOrders,
}
