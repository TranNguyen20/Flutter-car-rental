// order.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class Order {
  static const collection = 'orders';

  final String id;
  final String userId;            // User Id
  final String carId;             // Car Id
  final DateTime beginDateTime;   // BeginDateTime
  final DateTime endDateTime;     // EndDateTime
  final OrderStatus status;       // Status

  Order({
    required this.id,
    required this.userId,
    required this.carId,
    required this.beginDateTime,
    required this.endDateTime,
    required this.status,
  });

  Order copyWith({
    String? id,
    String? userId,
    String? carId,
    DateTime? beginDateTime,
    DateTime? endDateTime,
    OrderStatus? status,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      carId: carId ?? this.carId,
      beginDateTime: beginDateTime ?? this.beginDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      status: status ?? this.status,
    );
  }

  factory Order.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Order(
      id: doc.id,
      userId: d['userId'] ?? '',
      carId: d['carId'] ?? d['cardId'] ?? '',
      beginDateTime: _toDate(d['beginDateTime'] ?? d['beginAt']),
      endDateTime: _toDate(d['endDateTime'] ?? d['endAt']),
      status: enumFromString(OrderStatus.values, d['status']) ?? OrderStatus.pending,
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'carId': carId,
    'beginDateTime': Timestamp.fromDate(beginDateTime),
    'endDateTime': Timestamp.fromDate(endDateTime),
    'status': status.nameLower,
  };
}

DateTime _toDate(dynamic v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  return DateTime.fromMillisecondsSinceEpoch(0);
}
