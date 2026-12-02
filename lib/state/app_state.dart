import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/food_models.dart';

class SavedAddress {
  const SavedAddress({
    required this.label,
    required this.detail,
    required this.icon,
  });

  final String label;
  final String detail;
  final IconData icon;
}

class CartLine {
  const CartLine({
    required this.key,
    required this.dish,
    required this.quantity,
    this.extras = const <DishExtra>[],
  });

  final String key;
  final Dish dish;
  final int quantity;
  final List<DishExtra> extras;

  double get extrasUnitPrice =>
      extras.fold<double>(0, (sum, extra) => sum + extra.price);

  double get unitPrice => dish.price + extrasUnitPrice;

  double get total => unitPrice * quantity;
}

enum OrderStatus { preparing, onTheWay, delivered }

class OrderRecord {
  const OrderRecord({
    required this.id,
    required this.restaurantName,
    required this.itemsSummary,
    required this.lines,
    required this.addressLabel,
    required this.paymentMethod,
    required this.mode,
    required this.total,
    required this.status,
  });

  final String id;
  final String restaurantName;
  final String itemsSummary;
  final List<CartLine> lines;
  final String addressLabel;
  final String paymentMethod;
  final DeliveryMode mode;
  final double total;
  final OrderStatus status;

  OrderRecord copyWith({OrderStatus? status}) => OrderRecord(
    id: id,
    restaurantName: restaurantName,
    itemsSummary: itemsSummary,
    lines: lines,
    addressLabel: addressLabel,
    paymentMethod: paymentMethod,
    mode: mode,
    total: total,
    status: status ?? this.status,
  );
}

class AppState extends ChangeNotifier {
  final Map<String, CartLine> _cart = <String, CartLine>{};
  final Set<String> _favorites = <String>{'r3', 'r4'};

  final List<SavedAddress> _addresses = [
    const SavedAddress(
      label: 'Home',
      detail: 'Sukhumvit Soi 11, Khlong Toei Nuea, Bangkok 10110',
      icon: Icons.home_rounded,
    ),
    const SavedAddress(
      label: 'Office',
      detail: 'Empire Tower, 25th floor, Sathorn, Bangkok 10120',
      icon: Icons.work_rounded,
    ),
    const SavedAddress(
      label: 'Gym',
      detail: 'Lumpini Park, Rama IV Road, Bangkok 10330',
      icon: Icons.fitness_center_rounded,
    ),
  ];

  int _addressIndex = 0;
  DeliveryMode _mode = DeliveryMode.delivery;
  NavTab _tab = NavTab.home;
  String _paymentMethod = 'Visa ·· 4242';
  OrderRecord? _activeOrder;
  final List<OrderRecord> _placedPastOrders = [];
  int _nextOrderNum = 1042;

  static const paymentMethods = [
    'Visa ·· 4242',
    'PromptPay',
    'Cash on delivery',
  ];

  List<SavedAddress> get addresses => List.unmodifiable(_addresses);
  SavedAddress get selectedAddress => _addresses[_addressIndex];
  int get selectedAddressIndex => _addressIndex;

  DeliveryMode get mode => _mode;
  NavTab get currentTab => _tab;
  String get paymentMethod => _paymentMethod;
  OrderRecord? get activeOrder => _activeOrder;
  List<OrderRecord> get placedPastOrders => List.unmodifiable(_placedPastOrders);

  void setMode(DeliveryMode value) {
    if (_mode == value) return;
    _mode = value;
    notifyListeners();
  }

  void selectTab(NavTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  void selectAddress(int index) {
    if (index < 0 || index >= _addresses.length || index == _addressIndex) {
      return;
    }
    _addressIndex = index;
    notifyListeners();
  }

  void addAddress({
    required String label,
    required String detail,
    IconData icon = Icons.location_on_rounded,
  }) {
    final trimmedLabel = label.trim();
    final trimmedDetail = detail.trim();
    if (trimmedLabel.isEmpty || trimmedDetail.isEmpty) return;
    _addresses.add(
      SavedAddress(label: trimmedLabel, detail: trimmedDetail, icon: icon),
    );
    _addressIndex = _addresses.length - 1;
    notifyListeners();
  }

  void selectPaymentMethod(String method) {
    if (method == _paymentMethod) return;
    _paymentMethod = method;
    notifyListeners();
  }

  // ---------------------------------------------------------------- favourites
  bool isFavorite(String id) => _favorites.contains(id);

  int get favouriteCount => _favorites.length;

  void toggleFavorite(String id) {
    if (!_favorites.remove(id)) _favorites.add(id);
    notifyListeners();
  }

  // --------------------------------------------------------------------- cart
  static String _lineKey(String dishId, List<DishExtra> extras) {
    if (extras.isEmpty) return dishId;
    final sorted = extras.map((e) => e.label).toList()..sort();
    return '$dishId|${sorted.join(',')}';
  }

  int quantityOf(String dishId) => _cart.values
      .where((line) => line.dish.id == dishId)
      .fold(0, (sum, line) => sum + line.quantity);

  int get itemCount =>
      _cart.values.fold(0, (sum, line) => sum + line.quantity);

  List<CartLine> get lines => List.unmodifiable(_cart.values);

  double get subtotal =>
      _cart.values.fold<double>(0, (sum, line) => sum + line.total);

  double get deliveryFee =>
      _cart.isEmpty || _mode == DeliveryMode.pickup || subtotal >= 300
      ? 0
      : 15;

  double get total => subtotal + deliveryFee;

  void add(
    Dish dish, {
    int quantity = 1,
    List<DishExtra> extras = const <DishExtra>[],
  }) {
    if (quantity <= 0) return;
    final key = _lineKey(dish.id, extras);
    final existing = _cart[key];
    if (existing != null) {
      _cart[key] = CartLine(
        key: key,
        dish: dish,
        quantity: existing.quantity + quantity,
        extras: existing.extras,
      );
    } else {
      _cart[key] = CartLine(
        key: key,
        dish: dish,
        quantity: quantity,
        extras: List.unmodifiable(extras),
      );
    }
    notifyListeners();
  }

  void remove(String keyOrDishId, {int quantity = 1}) {
    if (quantity <= 0) return;
    var targetKey = _cart.containsKey(keyOrDishId) ? keyOrDishId : null;
    if (targetKey == null) {
      for (final entry in _cart.entries) {
        if (entry.value.dish.id == keyOrDishId) {
          targetKey = entry.key;
        }
      }
    }
    if (targetKey == null) return;
    final current = _cart[targetKey]!;
    final next = current.quantity - quantity;
    if (next <= 0) {
      _cart.remove(targetKey);
    } else {
      _cart[targetKey] = CartLine(
        key: current.key,
        dish: current.dish,
        quantity: next,
        extras: current.extras,
      );
    }
    notifyListeners();
  }

  void removeLine(String keyOrDishId) {
    if (_cart.remove(keyOrDishId) != null) {
      notifyListeners();
      return;
    }
    final keys = _cart.entries
        .where((e) => e.value.dish.id == keyOrDishId)
        .map((e) => e.key)
        .toList();
    if (keys.isEmpty) return;
    for (final k in keys) {
      _cart.remove(k);
    }
    notifyListeners();
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart.clear();
    notifyListeners();
  }

  // ------------------------------------------------------------------ checkout
  OrderRecord? placeOrder() {
    if (_cart.isEmpty) return null;
    final currentLines = lines;
    final firstDish = currentLines.first.dish;
    final restaurantNames = currentLines
        .map((line) => restaurantNameFor(line.dish))
        .toSet()
        .toList();
    final restaurantTitle = restaurantNames.length == 1
        ? restaurantNames.first
        : '${restaurantNameFor(firstDish)} + ${restaurantNames.length - 1} more';
    final totalItems = itemCount;
    final summary = totalItems == 1
        ? firstDish.name
        : '${firstDish.name} · $totalItems items';

    if (_activeOrder != null) {
      _placedPastOrders.insert(
        0,
        _activeOrder!.copyWith(status: OrderStatus.delivered),
      );
    }

    final order = OrderRecord(
      id: 'YM-${_nextOrderNum++}',
      restaurantName: restaurantTitle,
      itemsSummary: summary,
      lines: currentLines,
      addressLabel: selectedAddress.label,
      paymentMethod: _paymentMethod,
      mode: _mode,
      total: total,
      status: OrderStatus.preparing,
    );
    _activeOrder = order;
    _cart.clear();
    notifyListeners();
    return order;
  }

  void advanceActiveOrder() {
    final current = _activeOrder;
    if (current == null) return;
    switch (current.status) {
      case OrderStatus.preparing:
        _activeOrder = current.copyWith(status: OrderStatus.onTheWay);
      case OrderStatus.onTheWay:
        _placedPastOrders.insert(
          0,
          current.copyWith(status: OrderStatus.delivered),
        );
        _activeOrder = null;
      case OrderStatus.delivered:
        _placedPastOrders.insert(0, current);
        _activeOrder = null;
    }
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found above this widget.');
    return scope!.notifier!;
  }
}
