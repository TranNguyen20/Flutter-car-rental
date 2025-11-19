import 'package:cloud_firestore/cloud_firestore.dart';
import '../Domain/car.dart' as model;
import '../Domain/car_category.dart';

final db = FirebaseFirestore.instance;

CollectionReference<CarCategory> catCol() => db
    .collection(CarCategory.collection)
    .withConverter<CarCategory>(
  fromFirestore: (snap, _) => CarCategory.fromDoc(snap),
  toFirestore: (c, _) => c.toMap(),
);

CollectionReference<model.Car> carCol() => db
    .collection('cars')
    .withConverter<model.Car>(
  fromFirestore: (snap, _) => model.Car.fromMap(snap.id, snap.data()!),
  toFirestore: (c, _) => c.toMap(),
);