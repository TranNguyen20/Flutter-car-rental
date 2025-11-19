import 'package:cloud_firestore/cloud_firestore.dart';

import '../Domain/car_category.dart';
import '../Domain/car.dart' as model;
import '../Domain/firestore_refs.dart';


class CarRepository {
  Stream<List<model.Car>> watchAll({String? categoryId}) {
    final base = carCol(); // CollectionReference<model.Car>
    final q = (categoryId == null || categoryId.isEmpty || categoryId == 'All')
        ? base.orderBy('carName')
        : base.where('categoryId', isEqualTo: categoryId).orderBy('carName');

    return q.snapshots().map((qs) => qs.docs.map((d) => d.data()).toList());
  }

  Future<model.Car?> getById(String carId) async {
    final snap = await carCol().doc(carId).get();
    return snap.data();
  }

  Future<void> add({
    required String carName,
    required String brand,
    required int year,
    required num pricePerHour,
    required int seat,
    required String image,
    required model.CarStatus status,
    required model.CarType carType,
    required model.FuelType fuelType,
    required CarCategory category,
  }) async {
    final doc = carCol().doc();
    final catRef = FirebaseFirestore.instance
        .collection(CarCategory.collection)
        .doc(category.id);

    await doc.set(
      model.Car(
        id: doc.id,
        carName: carName,
        categoryId: category.id,
        brand: brand,
        year: year,
        status: status,
        carType: carType,
        pricePerHour: pricePerHour,
        fuelType: fuelType,
        seat: seat,
        image: image,
        categoryName: category.categoryName, // denormalize
        categoryRef: catRef,                 // ref
      ),
    );
  }

  Future<void> update({
    required model.Car car,
    CarCategory? newCategory,
  }) async {
    var data = car;
    if (newCategory != null && newCategory.id != car.categoryId) {
      final catRef = FirebaseFirestore.instance
          .collection(CarCategory.collection)
          .doc(newCategory.id);

      data = car.copyWith(
        categoryId: newCategory.id,
        categoryName: newCategory.categoryName,
        categoryRef: catRef,
      );
    }
    await carCol().doc(data.id).set(data, SetOptions(merge: true));
  }

  Future<void> changeCategory({
    required String carId,
    required CarCategory category,
  }) async {
    final catRef = FirebaseFirestore.instance
        .collection(CarCategory.collection)
        .doc(category.id);

    // ✅ Với withConverter, dùng update() khi gửi Map
    await carCol().doc(carId).update({
      'categoryId': category.id,
      'categoryName': category.categoryName,
      'categoryRef': catRef,
    });
  }

  Future<void> delete(String id) async {
    await carCol().doc(id).delete();
  }
}