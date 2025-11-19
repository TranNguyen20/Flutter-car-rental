import 'package:flutter/material.dart';

import '../Pages/auth_pages.dart';

Future<bool?> showLoginRequiredPopup(BuildContext context) async {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  final cardColor = isDark ? const Color(0xFF111827) : Colors.white;
  final textColor = isDark ? Colors.white : Colors.black87;
  final descColor = isDark ? Colors.white70 : Colors.black54;

  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        backgroundColor: cardColor,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 48,
                color: isDark ? Colors.amber[300] : Colors.amber[700],
              ),
              const SizedBox(height: 12),

              Text(
                "Yêu cầu đăng nhập",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                "Bạn cần đăng nhập để xem và chỉnh sửa thông tin tài khoản.",
                style: TextStyle(
                  fontSize: 14,
                  color: descColor,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Để sau",
                      style: TextStyle(
                        color: descColor,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginPage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Đăng nhập",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      );
    },
  );
}
