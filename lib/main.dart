import 'package:car_rent/theme/theme_controller.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'Features/Car/Services/auth_service.dart';
import 'Features/Presentation/Pages/car_crud_page.dart';
import 'Features/Presentation/Pages/car_list_page.dart';
import 'Features/Presentation/Pages/empty_page.dart';
import 'Features/Presentation/Pages/home_page.dart';
import 'Features/Presentation/Pages/setting_page.dart';
import 'Features/Presentation/Widgets/app_nav_bar.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AuthService.ensureGuest();

  //await seedDev();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<ThemeController>();

    return MaterialApp(
      title: 'Car Rental App',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeCtrl.themeMode,
      debugShowCheckedModeBanner: false,
      home: const RootNavigation(),
      //home: const CarCrudPage(),
    );
  }
}

class RootNavigation extends StatefulWidget {
  const RootNavigation({super.key});

  @override
  State<RootNavigation> createState() => _RootNavigationState();
}

class _RootNavigationState extends State<RootNavigation> {
  int _index = 0;

  final _pages = const [
    LoginButtonPage(),
    CarListPage(),
    EmptyPage(title: 'Đơn thuê'),
    EmptyPage(title: 'Thông báo'),
    SettingsPage(),
    CarCrudPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: AppNavBar(
        currentIndex: _index,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}


Future<void> seedDev() async {
  final fs = FirebaseFirestore.instance;

  try {
    // 1) Tạo category
    final catRef = fs.collection('car_categories').doc();
    await catRef.set({'categoryName': 'SUV'});

    final categoryRef = fs.doc('car_categories/${catRef.id}'); // DocumentReference chuẩn

    await fs.collection('cars').add({
      'carName': 'Test Car',
      'brand': 'BrandX',
      'image': 'https://picsum.photos/600/400',
      'pricePerHour': 150000.0, // ép double
      'year': 2023,             // int
      'seat': 5,                // int
      'carType': 'suv',
      'status': 'available',
      'fuelType': 'electric',
      'categoryId': catRef.id,
      'categoryRef': categoryRef, // ref đúng kiểu
    });

    print('✅ Seed xong: category=${catRef.id}');
  } catch (e, st) {
    print('❌ Seed lỗi: $e');
    print(st);
  }
}


