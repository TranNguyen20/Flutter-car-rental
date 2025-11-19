import 'package:cloud_firestore/cloud_firestore.dart';

import '../Domain/Car.dart';

class CarService {
  static final _col = FirebaseFirestore.instance.collection('cars');

  // Tạo
  static Future<String> addCar(Car car) async {
    final ref = await _col.add(car.toMap());
    return ref.id;
  }

  // Sửa
  static Future<void> updateCar(Car car) async {
    await _col.doc(car.id).update(car.toMap());
  }

  // Xóa
  static Future<void> deleteCar(String id) async {
    await _col.doc(id).delete();
  }

  // List realtime
  static Stream<List<Car>> streamCars() {
    return _col.orderBy('carName').snapshots().map(
          (snap) => snap.docs
          .map((e) => Car.fromMap(e.id, e.data()))
          .toList(),
    );
  }

  // Get by id (optional)
  static Future<Car?> getById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return Car.fromMap(doc.id, doc.data()!);
  }
}
