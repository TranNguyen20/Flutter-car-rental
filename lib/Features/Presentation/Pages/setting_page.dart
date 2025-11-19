import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../theme/theme_controller.dart';
import 'account_detail_page.dart';


class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<ThemeController>();
    final isDark = themeCtrl.isDark;

    final bgColor      = isDark ? const Color(0xFF05060A) : const Color(0xFFF3F4F6);
    final cardColor    = isDark ? const Color(0xFF111827) : Colors.white;
    final dividerColor = isDark ? Colors.white12 : Colors.black12;
    final textColor    = isDark ? Colors.white : Colors.black87;
    final iconColor    = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(16),
          width: 400,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                blurRadius: 24,
                offset: const Offset(0, 16),
                color: Colors.black.withOpacity(0.25),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Account
              _SettingsItem(
                icon: Icons.person_outline,
                label: 'Account',
                textColor: textColor,
                iconColor: iconColor,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AccountDetailPage()),
                  );
                },
              ),
              _SettingsDivider(color: dividerColor),

              // Notifications
              _SettingsItem(
                icon: Icons.notifications_none,
                label: 'Notifications',
                textColor: textColor,
                iconColor: iconColor,
                onTap: () {
                  // TODO: mở màn hình Notifications
                },
              ),
              _SettingsDivider(color: dividerColor),

              // Privacy
              _SettingsItem(
                icon: Icons.lock_outline,
                label: 'Privacy',
                textColor: textColor,
                iconColor: iconColor,
                onTap: () {
                  // TODO: mở màn hình Privacy
                },
              ),
              _SettingsDivider(color: dividerColor),

              // Appearance (đổi theme – chỉ cần bấm/swap trên switch)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.dark_mode_outlined, color: iconColor),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Appearance',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
                    Switch(
                      value: isDark,
                      onChanged: (value) {
                        themeCtrl.toggleTheme(value); // tap hoặc swipe đều được
                      },
                    ),
                  ],
                ),
              ),
              _SettingsDivider(color: dividerColor),

              // Help
              _SettingsItem(
                icon: Icons.help_outline,
                label: 'Help',
                textColor: textColor,
                iconColor: iconColor,
                onTap: () {
                  // TODO: mở màn hình Help
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color textColor;
  final Color iconColor;

  const _SettingsItem({
    required this.icon,
    required this.label,
    required this.textColor,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: iconColor),
          ],
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  final Color color;
  const _SettingsDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.8,
      color: color,
    );
  }
}
