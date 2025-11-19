import 'package:flutter/material.dart';

import '../../Car/Services/auth_service.dart';
import '../../Car/Services/user_service.dart';
import 'auth_pages.dart';

class LoginButtonPage extends StatefulWidget {
  const LoginButtonPage({super.key});

  @override
  State<LoginButtonPage> createState() => _LoginButtonPageState();
}

class _LoginButtonPageState extends State<LoginButtonPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tài Khoản"),
      ),
      body: Center(
        child: StreamBuilder(
          stream: AuthService.authStateChanges(),
          builder: (context, snapshot) {
            final user = snapshot.data;

            // Guest
            if (user == null || user.isAnonymous) {
              return _buildGuestUI(context);
            }

            // Logged In
            return _buildUserInfoUI(context, user);
          },
        ),
      ),
    );
  }

  // UI cho Guest
  Widget _buildGuestUI(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.person_outline, size: 80, color: Colors.grey),
        const SizedBox(height: 12),
        const Text(
          "Bạn đang dùng tài khoản khách",
          style: TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          },
          child: const Text(
            "Đăng nhập / Đăng ký",
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  // UI cho user đã login
  Widget _buildUserInfoUI(BuildContext context, user) {
    final uid = user.uid;

    return FutureBuilder(
      future: UserProfileService.getUser(uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final profile = snapshot.data!;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 12),

            // Username
            Text(
              profile.userName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            // Email
            Text(
              profile.email,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 6),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: () async {
                await AuthService.logout();
              },
              child: const Text(
                "Đăng xuất",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        );
      },
    );
  }
}
