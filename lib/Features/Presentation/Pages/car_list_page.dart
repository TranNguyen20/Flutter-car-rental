import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../Car/Domain/Car.dart';
import '../Widgets/car_card.dart';
import 'car_detail.dart';

class CarListPage extends StatefulWidget {
  const CarListPage({super.key});

  @override
  State<CarListPage> createState() => _CarListPageState();
}

class _CarListPageState extends State<CarListPage> {
  final _searchCtrl = TextEditingController();
  List<String> _chips = ['All'];  int _selectedChip = 0;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() {})); // cập nhật khi gõ search
    FirebaseFirestore.instance
        .collection('car_categories')
        .snapshots()
        .listen((snapshot) {
      if (!mounted) return;
      setState(() {
        _chips = ['All']; // reset lại
        _chips.addAll(
          snapshot.docs
              .map((d) => (d.data()['categoryName'] ?? '').toString())
              .where((name) => name.isNotEmpty),
        );
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Tạo query theo chip + search
  Query<Map<String, dynamic>> _buildQuery() {
    return FirebaseFirestore.instance
        .collection('cars')
        .orderBy('carName');
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Container(
        color: isDark ? const Color(0xFF0B1220) : const Color(0xFFF5F7FA),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Header
            Row(
              children: [
                Text(
                  'Car Rental App',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.settings_suggest_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Tìm kiếm
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search for a car...',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Filter chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _chips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final selected = i == _selectedChip;
                  return ChoiceChip(
                    selected: selected,
                    label: Text(_chips[i]),
                    onSelected: (_) => setState(() => _selectedChip = i),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Danh sách xe từ Firestore
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _buildQuery().snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ));
                }
                if (snap.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Lỗi tải dữ liệu: ${snap.error}'),
                  );
                }

                // Map -> Car, áp dụng search (client-side)
                final docs = snap.data?.docs ?? [];
                final keyword = _searchCtrl.text.trim().toLowerCase();

                // ✅ chip đang chọn
                final selected =
                (_selectedChip >= 0 && _selectedChip < _chips.length)
                    ? _chips[_selectedChip]
                    : 'All';

                final cars = docs.map((d) {
                  final data = d.data();
                  return Car.fromMap(d.id, data);
                }).where((c) {
                  // 1) Lọc theo search
                  if (keyword.isNotEmpty) {
                    final haystack = '${c.carName} ${c.brand}'.toLowerCase();
                    if (!haystack.contains(keyword)) return false;
                  }

                  // 2) Lọc theo category (tên danh mục)
                  if (selected != 'All') {
                    final catName = (c.categoryName ?? '').toString();
                    if (catName != selected) return false;
                  }

                  return true;
                }).toList();


                if (cars.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Không có xe phù hợp.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                }

                // Render CarCard
                return Column(
                  children: [
                    for (final c in cars) ...[
                      GestureDetector(
                        onTap: () {
                          final url = c.detailUrl ?? '';
                          if (url.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Xe này chưa có trang chi tiết.')),
                            );
                            return;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CarDetailPage(
                                title: c.carName,
                                url: url,
                              ),
                            ),
                          );
                        },
                        child: CarCard(
                          title: c.carName,
                          subtitle: '${c.brand} – ${c.seat} chỗ',
                          price: c.pricePerHour,
                          unit: 'đ / giờ',
                          imageUrl: c.image,
                          meta: [
                            IconLabel(Icons.people_alt_rounded, '${c.seat}'),
                            IconLabel(Icons.settings_suggest_rounded, 'Tự động'),
                            IconLabel(Icons.calendar_month_rounded, c.year.toString()),
                            IconLabel(
                              fuelDisplay(c.fuelType).icon,
                              fuelDisplay(c.fuelType).label,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );

              },
            ),
          ],
        ),
      ),
    );
  }
}


// Helpers nhãn enum (đặt trên cùng file hoặc tạo utils riêng)
String statusLabel(s) {
  switch (s.toString()) {
    case 'CarStatus.available': return 'Có sẵn';
    case 'CarStatus.rented': return 'Đang thuê';
    case 'CarStatus.maintenance': return 'Bảo trì';
    case 'CarStatus.inactive': return 'Ngừng';
  }
  return s.toString();
}
String typeLabel(t) {
  switch (t.toString()) {
    case 'CarType.suv': return 'SUV';
    case 'CarType.sedan': return 'Sedan';
    case 'CarType.hatchback': return 'Hatchback';
    case 'CarType.crossover': return 'Crossover';
    case 'CarType.luxury': return 'Luxury';
    case 'CarType.pickup': return 'Pickup';
    case 'CarType.van': return 'Van';
    case 'CarType.coupe': return 'Coupe';
    default: return 'Khác';
  }
}
String fuelLabel(f) {
  switch (f.toString()) {
    case 'FuelType.gas': return 'Xăng';
    case 'FuelType.diesel': return 'Dầu';
    case 'FuelType.electric': return 'Điện';
    case 'FuelType.hybrid': return 'Hybrid';
    default: return 'Khác';
  }
}