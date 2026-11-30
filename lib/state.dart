import 'package:flutter/widgets.dart';

import 'data.dart';

class AppState extends ChangeNotifier {
  String? email;
  final Map<String, int> cart = {};
  int _orderNumber = 1041;
  int? lastOrder;

  bool get signedIn => email != null;
  String get name {
    final local = (email ?? '').split('@').first;
    return local.isEmpty ? '' : local[0].toUpperCase() + local.substring(1);
  }

  int get itemCount => cart.values.fold(0, (a, b) => a + b);
  int get totalCents =>
      cart.entries.fold(0, (a, e) => a + drinkById(e.key).cents * e.value);

  void signIn(String address) {
    email = address;
    notifyListeners();
  }

  void signOut() {
    email = null;
    cart.clear();
    lastOrder = null;
    notifyListeners();
  }

  void add(String id) {
    cart[id] = (cart[id] ?? 0) + 1;
    notifyListeners();
  }

  void remove(String id) {
    final n = (cart[id] ?? 0) - 1;
    if (n <= 0) {
      cart.remove(id);
    } else {
      cart[id] = n;
    }
    notifyListeners();
  }

  int placeOrder() {
    lastOrder = ++_orderNumber;
    cart.clear();
    notifyListeners();
    return lastOrder!;
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
