// lib/domain/car.dart

import 'package:cloud_firestore/cloud_firestore.dart';

enum CarStatus { available, rented, maintenance, inactive }
enum CarType { suv, sedan, hatchback, crossover, luxury, pickup, van, coupe, other }
enum FuelType { gas, diesel, electric, hybrid, other }

class Car {
  final String id;
  final String carName;
  final String categoryId;
  final String brand;
  final int year;
  final CarStatus status;
  final CarType carType;
  final num pricePerHour;
  final FuelType fuelType;
  final int seat;
  final String image;
  final String? categoryName;
  final DocumentReference<Map<String, dynamic>>? categoryRef; // trỏ tới /car_categories/{id}
  final String? detailUrl;

  const Car({
    required this.id,
    required this.carName,
    required this.categoryId,
    required this.brand,
    required this.year,
    required this.status,
    required this.carType,
    required this.pricePerHour,
    required this.fuelType,
    required this.seat,
    required this.image,
    this.categoryName,
    this.categoryRef,
    this.detailUrl,
  });

  static String _statusToStr(CarStatus s) => switch (s) {
    CarStatus.available => 'available',
    CarStatus.rented => 'rented',
    CarStatus.maintenance => 'maintenance',
    CarStatus.inactive => 'inactive',
  };
  static CarStatus _statusFrom(dynamic v) {
    if (v is int) return CarStatus.values.asMap()[v] ?? CarStatus.available;
    final s = (v ?? '').toString().toLowerCase();
    switch (s) {
      case 'rented': return CarStatus.rented;
      case 'maintenance': return CarStatus.maintenance;
      case 'inactive': return CarStatus.inactive;
      default: return CarStatus.available;
    }
  }
  static String _typeToStr(CarType t) => switch (t) {
    CarType.suv => 'suv', CarType.sedan => 'sedan', CarType.hatchback => 'hatchback',
    CarType.crossover => 'crossover', CarType.luxury => 'luxury', CarType.pickup => 'pickup',
    CarType.van => 'van', CarType.coupe => 'coupe', CarType.other => 'other',
  };
  static CarType _typeFrom(dynamic v) {
    if (v is int) return CarType.values.asMap()[v] ?? CarType.other;
    final s = (v ?? '').toString().toLowerCase();
    switch (s) {
      case 'suv': return CarType.suv;
      case 'sedan': return CarType.sedan;
      case 'hatchback': return CarType.hatchback;
      case 'crossover': return CarType.crossover;
      case 'luxury': return CarType.luxury;
      case 'pickup': return CarType.pickup;
      case 'van': return CarType.van;
      case 'coupe': return CarType.coupe;
      default: return CarType.other;
    }
  }
  static String _fuelToStr(FuelType f) => switch (f) {
    FuelType.gas => 'gas', FuelType.diesel => 'diesel', FuelType.electric => 'electric',
    FuelType.hybrid => 'hybrid', FuelType.other => 'other',
  };
  static FuelType _fuelFrom(dynamic v) {
    if (v is int) return FuelType.values.asMap()[v] ?? FuelType.other;
    final s = (v ?? '').toString().toLowerCase();
    switch (s) {
      case 'gas': return FuelType.gas;
      case 'diesel': return FuelType.diesel;
      case 'electric': return FuelType.electric;
      case 'hybrid': return FuelType.hybrid;
      default: return FuelType.other;
    }
  }

  // ---------- (De)serialize ----------
  factory Car.fromMap(String id, Map<String, dynamic> d) => Car(
    id: id,
    carName: (d['carName'] ?? '').toString(),
    categoryId: (d['categoryId'] ?? '').toString(),
    brand: (d['brand'] ?? '').toString(),
    year: _toInt(d['year']),
    status: _statusFrom(d['status']),
    carType: _typeFrom(d['carType']),
    pricePerHour: _toNum(d['pricePerHour']),
    fuelType: _fuelFrom(d['fuelType']),
    seat: _toInt(d['seat']),
    image: (d['image'] ?? '').toString(),
    detailUrl: (d['detailUrl'] ?? '').toString(),
    categoryName: d['categoryName'] as String?, // ▼ mới
    categoryRef: d['categoryRef'] is DocumentReference
        ? d['categoryRef'] as DocumentReference<Map<String, dynamic>>?
        : null, // ▼ mới
  );

  Map<String, dynamic> toMap() => {
    'carName': carName,
    'categoryId': categoryId,
    'brand': brand,
    'year': year,
    'status': _statusToStr(status),
    'carType': _typeToStr(carType),
    'pricePerHour': pricePerHour,
    'fuelType': _fuelToStr(fuelType),
    'seat': seat,
    'image': image,
    // ▼ mới
    'categoryName': categoryName,
    'categoryRef': categoryRef,
    if (detailUrl != null && detailUrl!.isNotEmpty)
      'detailUrl': detailUrl,
  };

  Car copyWith({
    String? id,
    String? carName,
    String? categoryId,
    String? brand,
    int? year,
    CarStatus? status,
    CarType? carType,
    num? pricePerHour,
    FuelType? fuelType,
    int? seat,
    String? image,
    String? categoryName,
    DocumentReference<Map<String, dynamic>>? categoryRef,
  }) {
    return Car(
      id: id ?? this.id,
      carName: carName ?? this.carName,
      categoryId: categoryId ?? this.categoryId,
      brand: brand ?? this.brand,
      year: year ?? this.year,
      status: status ?? this.status,
      carType: carType ?? this.carType,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      fuelType: fuelType ?? this.fuelType,
      seat: seat ?? this.seat,
      image: image ?? this.image,
      categoryName: categoryName ?? this.categoryName,
      categoryRef: categoryRef ?? this.categoryRef,
    );
  }

  // ---------- safe parsers ----------
  static int _toInt(dynamic v) {
    if (v is int) return v; if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }
  static num _toNum(dynamic v) {
    if (v is num) return v;
    return num.tryParse('$v') ?? 0;
  }
}
