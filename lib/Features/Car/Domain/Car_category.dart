// lib/Features/Car/Domain/Car_category.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class CarCategory {
  static const String collection = 'car_categories';

  final String id;
  final String categoryName;

  CarCategory({required this.id, required this.categoryName});

  factory CarCategory.fromDoc(DocumentSnapshot d) {
    final data = d.data() as Map<String, dynamic>? ?? {};
    return CarCategory(
      id: d.id,
      categoryName: (data['categoryName'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
    'categoryName': categoryName,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is CarCategory && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CarCategory($id)';
}
