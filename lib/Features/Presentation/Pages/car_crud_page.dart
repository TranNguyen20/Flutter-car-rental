// lib/Features/Page/Car/car_crud_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../Car/Domain/Car.dart';
import '../../Car/Domain/Car_category.dart';
import '../../Car/Services/car_service.dart';

class CarCrudPage extends StatefulWidget {
  const CarCrudPage({super.key});
  @override
  State<CarCrudPage> createState() => _CarCrudPageState();
}

class _CarCrudPageState extends State<CarCrudPage>{

  // category
  List<CarCategory> _categories = [];
  CarCategory? _selectedCategory;
  // Text controllers
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _categoryId = TextEditingController(text: 'suv'); // gõ id/slug category
  final _year = TextEditingController(text: '2023');
  final _price = TextEditingController(text: '1500000');
  final _seat = TextEditingController(text: '5');
  final _image = TextEditingController(text: 'https://picsum.photos/800/300');
  final _detailUrl = TextEditingController();



  // Dropdown (enum) state
  CarStatus _status = CarStatus.available;
  CarType _carType = CarType.suv;
  FuelType _fuelType = FuelType.electric;

  Car? _editing;

  // ------- helpers enum <-> label -------
  String statusLabel(CarStatus s) => switch (s) {
    CarStatus.available => 'Có sẵn',
    CarStatus.rented => 'Đang thuê',
    CarStatus.maintenance => 'Bảo trì',
    CarStatus.inactive => 'Ngừng',
  };
  String typeLabel(CarType t) => switch (t) {
    CarType.suv => 'SUV',
    CarType.sedan => 'Sedan',
    CarType.hatchback => 'Hatchback',
    CarType.crossover => 'Crossover',
    CarType.luxury => 'Luxury',
    CarType.pickup => 'Pickup',
    CarType.van => 'Van',
    CarType.coupe => 'Coupe',
    CarType.other => 'Khác',
  };
  String fuelLabel(FuelType f) => switch (f) {
    FuelType.gas => 'Xăng',
    FuelType.diesel => 'Dầu',
    FuelType.electric => 'Điện',
    FuelType.hybrid => 'Hybrid',
    FuelType.other => 'Khác',
  };

  Color statusColor(CarStatus s) => switch (s) {
    CarStatus.available => Colors.green,
    CarStatus.rented => Colors.orange,
    CarStatus.maintenance => Colors.amber,
    CarStatus.inactive => Colors.grey,
  };

  void _resetForm() {
    _editing = null;
    _name.clear();
    _brand.clear();
    _categoryId.text = 'suv';
    _year.text = '2023';
    _price.text = '1500000';
    _seat.text = '5';
    _image.text = 'https://picsum.photos/800/300';
    _status = CarStatus.available;
    _carType = CarType.suv;
    _fuelType = FuelType.electric;
    _detailUrl.clear();
    setState(() {});
  }

  Future<void> _save() async {
    // validate sơ bộ
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tên xe không được trống')),
      );
      return;
    }

    final cat = _selectedCategory;
    final catRef = (cat == null)
        ? null
        : FirebaseFirestore.instance
        .collection(CarCategory.collection)
        .doc(cat.id);
    final car = Car(
      id: _editing?.id ?? '',
      carName: _name.text.trim(),
      categoryId: _selectedCategory?.id ?? '',
      brand: _brand.text.trim(),
      year: int.tryParse(_year.text.trim()) ?? 0,
      status: _status,
      carType: _carType,
      pricePerHour: num.tryParse(_price.text.trim()) ?? 0,
      fuelType: _fuelType,
      seat: int.tryParse(_seat.text.trim()) ?? 0,
      image: _image.text.trim(),
      categoryName: cat?.categoryName,
      categoryRef: catRef,
      detailUrl: _detailUrl.text.trim(),

    );

    // if (_editing == null) {
    //   await CarService.addCar(car);
    // } else {
    //   await CarService.updateCar(car);
    // }
    // if (mounted) Navigator.pop(context);
    try {
      if (_editing == null) {
        await CarService.addCar(car);
      } else {
        await CarService.updateCar(car);
      }
      if (mounted) Navigator.pop(context);
    } on FirebaseException catch (e) {
      debugPrint('FIRESTORE ERROR: ${e.code} | ${e.message}');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Firestore: ${e.code}')));
    }
  }

  void _openForm({Car? car}) {
    final validSelected = (_selectedCategory != null &&
        _categories.any((c) => c.id == _selectedCategory!.id))
        ? _selectedCategory
        : null;

    if (car != null) {
      _editing = car;
      _name.text = car.carName;
      _brand.text = car.brand;
      _selectedCategory = _categories.firstWhere(
            (c) => c.id == car.categoryId,
        orElse: () => _categories.isNotEmpty ? _categories.first : CarCategory(id: '', categoryName: ''),
      );
      _year.text = '${car.year}';
      _price.text = '${car.pricePerHour}';
      _seat.text = '${car.seat}';
      _image.text = car.image;
      _status = car.status;
      _carType = car.carType;
      _fuelType = car.fuelType;
      _detailUrl.text = car.detailUrl ?? '';
    } else {
      _resetForm();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16, right: 16, top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(_editing == null ? 'Thêm xe' : 'Sửa xe',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),

              // hàng 1: tên, hãng
              Row(
                children: [
                  Expanded(child: _T(_name, 'Tên xe')),
                  const SizedBox(width: 10),
                  Expanded(child: _T(_brand, 'Hãng')),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children:[
                  Expanded(child: _T(_detailUrl, 'Url Bài viết chi tiết')),
                ]
              ),
              const SizedBox(height: 10),

              // hàng 2: categoryId, năm
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<CarCategory>(
                      value: validSelected,
                      items: _categories.map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.categoryName),
                      )).toList(),
                      decoration: const InputDecoration(
                        labelText: 'Danh mục',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(() => _selectedCategory = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _T(_year, 'Năm', type: TextInputType.number)),
                ],
              ),

              const SizedBox(height: 10),

              // hàng 3: giá, số ghế
              Row(
                children: [
                  Expanded(child: _T(_price, 'Giá/giờ', type: TextInputType.number)),
                  const SizedBox(width: 10),
                  Expanded(child: _T(_seat, 'Số ghế', type: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 10),

              // enum dropdowns
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<CarStatus>(
                      value: _status,
                      decoration: const InputDecoration(
                          labelText: 'Trạng thái', border: OutlineInputBorder()),
                      items: CarStatus.values.map((e) =>
                          DropdownMenuItem(value: e, child: Text(statusLabel(e)))
                      ).toList(),
                      onChanged: (v) => setState(() => _status = v ?? _status),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<CarType>(
                      value: _carType,
                      decoration: const InputDecoration(
                          labelText: 'Loại xe', border: OutlineInputBorder()),
                      items: CarType.values.map((e) =>
                          DropdownMenuItem(value: e, child: Text(typeLabel(e)))
                      ).toList(),
                      onChanged: (v) => setState(() => _carType = v ?? _carType),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<FuelType>(
                value: _fuelType,
                decoration: const InputDecoration(
                    labelText: 'Nhiên liệu', border: OutlineInputBorder()),
                items: FuelType.values.map((e) =>
                    DropdownMenuItem(value: e, child: Text(fuelLabel(e)))
                ).toList(),
                onChanged: (v) => setState(() => _fuelType = v ?? _fuelType),
              ),
              const SizedBox(height: 10),

              _T(_image, 'Ảnh (URL)'),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: const Text('Lưu'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (_editing != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () { Navigator.pop(context); _resetForm(); },
                        icon: const Icon(Icons.add),
                        label: const Text('Thêm mới'),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ).then((_) => _resetForm());
  }

  void _openCategoryManager() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Thêm danh mục mới'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Tên danh mục'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await CarCategoryService.addCategory(name);
                Navigator.pop(context);
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Car – Firestore CRUD (Test)')),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'btn-category',
            onPressed: _openCategoryManager,
            icon: const Icon(Icons.category),
            label: const Text('Danh mục'),
          ),

          const SizedBox(width: 12),
          FloatingActionButton(
            heroTag: 'btn-add-car',
            onPressed: () => _openForm(),
            tooltip: 'Thêm xe mới',
            child: const Icon(Icons.add),
          ),
        ],
      ),

      body: StreamBuilder<List<Car>>(
        stream: CarService.streamCars(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Lỗi: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('Chưa có xe nào'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final c = items[i];
              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ảnh
                    AspectRatio(
                      aspectRatio: 3/1,
                      child: Ink.image(
                        image: NetworkImage(c.image),
                        fit: BoxFit.cover,
                        child: InkWell(onTap: () => _openForm(car: c)),
                      ),
                    ),
                    ListTile(
                      title: Text('${c.carName} • ${c.brand}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          'Năm: ${c.year} | Ghế: ${c.seat} | ${c.pricePerHour}/h'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Sửa',
                            icon: const Icon(Icons.edit),
                            onPressed: () => _openForm(car: c),
                          ),
                          IconButton(
                            tooltip: 'Xoá',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async => CarService.deleteCar(c.id),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          Chip(
                            backgroundColor: statusColor(c.status).withOpacity(.15),
                            labelStyle: TextStyle(color: statusColor(c.status)),
                            label: Text(statusLabel(c.status)),
                          ),
                          Chip(label: Text('Loại: ${typeLabel(c.carType)}')),
                          Chip(label: Text('Nhiên liệu: ${fuelLabel(c.fuelType)}')),
                          Chip(label: Text('Cat: ${c.categoryName ?? '-' }')),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    CarCategoryService.streamCategories().listen((cats) {
      if (!mounted) return;
      setState(() {
        _categories = cats;
        if (_selectedCategory != null &&
            !cats.any((c) => c.id == _selectedCategory!.id)) {
          _selectedCategory = null;
        }
        _selectedCategory ??= cats.isNotEmpty ? cats.first : null;
      });
    });
  }
}

class _T extends StatelessWidget {
  final TextEditingController c;
  final String hint;
  final TextInputType? type;
  const _T(this.c, this.hint, {this.type});
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: c,
      keyboardType: type,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
      ).copyWith(labelText: hint),
    );
  }
}


class CarCategoryService {
  static final _col = FirebaseFirestore.instance.collection(CarCategory.collection);

  static Stream<List<CarCategory>> streamCategories() {
    return _col.snapshots().map(
          (snap) => snap.docs.map((d) => CarCategory.fromDoc(d)).toList(),
    );
  }

  static Future<void> addCategory(String name) async {
    final doc = _col.doc();
    await doc.set({'categoryName': name});
  }

  static Future<void> updateCategory(CarCategory category) async {
    await _col.doc(category.id).update({'categoryName': category.categoryName});
  }

  static Future<void> deleteCategory(String id) async {
    await _col.doc(id).delete();
  }
}

