import 'package:flutter/material.dart';

import '../../Car/Domain/Car.dart';

class IconLabel {
  final IconData icon;
  final String text;
  const IconLabel(this.icon, this.text);
}

class CarCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final num price;          // giá theo giờ
  final String unit;        // ví dụ: "đ / giờ"
  final String imageUrl;

  /// Hàng icon ngắn (ví dụ: 5 chỗ, tự động, điện/xăng...)
  final List<IconLabel> meta;

  const CarCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.unit,
    required this.imageUrl,
    required this.meta,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF162233) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark
            ? null
            : [BoxShadow(color: Colors.black12, blurRadius: 16, offset: const Offset(0, 8))],
        border: isDark ? Border.all(color: Colors.white10) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ảnh header
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: AspectRatio(
              aspectRatio: 3 / 1,
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên & giá
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${_moneyVN(price)} $unit',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 10),

                // ===== Hàng icon như mẫu bạn muốn =====
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: meta.map((m) => _iconText(context, m.icon, m.text)).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconText(BuildContext context, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  String _moneyVN(num vnd) {
    final s = vnd.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buf.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buf.write(',');
    }
    return buf.toString();
  }
}

class FuelDisplay {
  final IconData icon;
  final String label;
  const FuelDisplay(this.icon, this.label);
}

FuelDisplay fuelDisplay(FuelType type) {
  switch (type) {
    case FuelType.electric:
      return const FuelDisplay(Icons.bolt_rounded, 'Điện');
    case FuelType.gas:
      return const FuelDisplay(Icons.local_gas_station_rounded, 'Xăng');
    case FuelType.diesel:
      return const FuelDisplay(Icons.local_gas_station_rounded, 'Dầu');
    case FuelType.hybrid:
      return const FuelDisplay(Icons.electric_car_rounded, 'Hybrid');
    default:
      return const FuelDisplay(Icons.help_outline_rounded, 'Khác');
  }
}