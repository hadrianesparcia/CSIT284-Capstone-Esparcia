import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';
import '../models/order.dart';

/// App state: cart is local, orders live in Cloud Firestore (CRUD).
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  final _orders = FirebaseFirestore.instance.collection('orders');

  final List<CartLine> cart = [];
  List<Order> orders = [];
  String? studentId;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  int get cartCount => cart.fold(0, (s, l) => s + l.qty);
  double get cartTotal => cart.fold(0, (s, l) => s + l.subtotal);

  void addToCart(MenuItem item) {
    final i = cart.indexWhere((l) => l.item.id == item.id);
    if (i >= 0) {
      cart[i].qty++;
    } else {
      cart.add(CartLine(item, 1));
    }
    notifyListeners();
  }

  void decrease(CartLine line) {
    line.qty--;
    if (line.qty <= 0) cart.remove(line);
    notifyListeners();
  }

  void increase(CartLine line) {
    line.qty++;
    notifyListeners();
  }

  void removeLine(CartLine line) {
    cart.remove(line);
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  /// READ: listens to this student's orders in real time.
  void listenToOrders(String id) {
    studentId = id;
    _sub?.cancel();
    _sub = _orders.where('studentId', isEqualTo: id).snapshots().listen((snap) {
      orders = snap.docs.map(Order.fromDoc).toList()
        ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
      notifyListeners();
    });
  }

  /// CREATE: saves a new order.
  Future<void> placeOrder(String id) async {
    if (cart.isEmpty) return;
    final order = Order(
      id: '',
      studentId: id,
      lines: cart.map((l) => CartLine(l.item, l.qty)).toList(),
      placedAt: DateTime.now(),
    );
    await _orders.add(order.toMap());
    cart.clear();
    listenToOrders(id);
    notifyListeners();
  }

  /// UPDATE: simulates the canteen staff marking an order as ready.
  Future<void> markReady(Order order) async {
    await _orders.doc(order.id).update({'status': OrderStatus.ready.name});
  }

  /// DELETE: cancels (deletes) a pending order.
  Future<void> cancelOrder(Order order) async {
    if (order.status != OrderStatus.pending) return;
    await _orders.doc(order.id).delete();
  }
}