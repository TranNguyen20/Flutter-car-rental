enum CarStatus { available, maintenance, unavailable, inactive }
enum CarType { sedan, suv, hatchback, pickup, van, other }
enum FuelType { petrol, diesel, electric, hybrid, other }

enum OrderStatus { pending, confirmed, cancelled, completed }

enum NotificationType { system, promotion, booking }

extension EnumX on Enum {
  String get nameLower => name.toLowerCase();
}

T? enumFromString<T extends Enum>(Iterable<T> values, String? raw) {
  if (raw == null) return null;
  return values.firstWhere(
        (e) => e.name.toLowerCase() == raw.toLowerCase(),
    orElse: () => values.first,
  );
}