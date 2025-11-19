import 'package:cloud_firestore/cloud_firestore.dart';
import '../Domain/firestore_refs.dart';
import '../Domain/car_category.dart';

class CategoryRepository {
  Stream<List<CarCategory>> watchAll() {
    return catCol().orderBy('categoryName').snapshots().map(
          (qs) => qs.docs.map((d) => d.data()).toList(),
    );
  }

  Future<void> add(String name) async {
    final doc = catCol().doc();
    await doc.set(CarCategory(id: doc.id, categoryName: name));
  }

  Future<void> update(CarCategory c) async {
    await catCol().doc(c.id).set(c, SetOptions(merge: true));
  }

  Future<void> delete(String id) async {
    await catCol().doc(id).delete();
  }
}
