import 'package:cloud_firestore/cloud_firestore.dart';
import 'menu_item.dart';

enum OrderStatus { pending, ready }

class CartLine {
  final MenuItem item;
  int qty;
  CartLine(this.item, this.qty);
  double get subtotal => item.price * qty;

  Map<String, dynamic> toMap() => {
        'id': item.id,
        'name': item.name,
        'category': item.category,
        'price': item.price,
        'qty': qty,
      };

  factory CartLine.fromMap(Map<String, dynamic> m) => CartLine(
        MenuItem(
          id: m['id'] as int,
          name: m['name'] as String,
          category: m['category'] as String,
          price: (m['price'] as num).toDouble(),
        ),
        m['qty'] as int,
      );
}

class Order {
  final String id; // Firestore document id
  final String studentId;
  final List<CartLine> lines;
  final DateTime placedAt;
  OrderStatus status;

  Order({
    required this.id,
    required this.studentId,
    required this.lines,
    required this.placedAt,
    this.status = OrderStatus.pending,
  });

  double get total => lines.fold(0, (sum, l) => sum + l.subtotal);

  Map<String, dynamic> toMap() => {
        'studentId': studentId,
        'lines': lines.map((l) => l.toMap()).toList(),
        'placedAt': Timestamp.fromDate(placedAt),
        'status': status.name,
        'total': total,
      };

  factory Order.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Order(
      id: doc.id,
      studentId: d['studentId'] as String,
      lines: (d['lines'] as List)
          .map((e) => CartLine.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      placedAt: (d['placedAt'] as Timestamp).toDate(),
      status: d['status'] == 'ready' ? OrderStatus.ready : OrderStatus.pending,
    );
  }
}