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

enum Remarks { cash, fonepay, credit, others }

enum Type { store, lc, delivery }

enum Credits { paid, pending }

enum HomeState {
  home,
  inventoryReport,
  history,
  salesOrders,
  purchaseOrders,
  analytics,
  podHistory,
  podPurchaseOrders,
  snacksHistory,
  snacksPurchaseOrders,
}
