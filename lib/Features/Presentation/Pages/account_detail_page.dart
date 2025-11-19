import 'package:car_rent/Features/Presentation/Pages/auth_pages.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../Widgets/login_required_popup.dart';

class AccountDetailPage extends StatefulWidget {
  const AccountDetailPage({super.key});

  @override
  State<AccountDetailPage> createState() => _AccountDetailPageState();
}

class _AccountDetailPageState extends State<AccountDetailPage> {
  // Profile controllers
  final _displayNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  // Change email
  final _newEmailCtrl = TextEditingController();
  final _emailPasswordConfirmCtrl = TextEditingController();

  // Change password
  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmNewPassCtrl = TextEditingController();

  bool _savingProfile = false;
  bool _changingEmail = false;
  bool _changingPassword = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLogin();
    });
  }

  Future<void> _checkLogin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) {
      final goLogin = await showLoginRequiredPopup(context);
      if (!mounted) return;

      if (goLogin == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginPage(),
          ),
        );
      } else {
        Navigator.pop(context);
      }
    }
  }


  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _phoneCtrl.dispose();
    _newEmailCtrl.dispose();
    _emailPasswordConfirmCtrl.dispose();
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmNewPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _savingProfile = true);
    try {
      // TODO: gọi service cập nhật tên / phone, ví dụ Firestore / API
      // await UserService.updateProfile(...);

      // demo: delay cho có cảm giác loading
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _changeEmail() async {
    setState(() => _changingEmail = true);
    try {
      // TODO: gọi FirebaseAuth.currentUser!.updateEmail(...) + reauth…
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _changingEmail = false);
    }
  }

  Future<void> _changePassword() async {
    if (_newPassCtrl.text != _confirmNewPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New password not match')),
      );
      return;
    }

    setState(() => _changingPassword = true);
    try {
      // TODO: re-auth + updatePassword
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _changingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor    = isDark ? const Color(0xFF05060A) : const Color(0xFFF3F4F6);
    final cardColor  = isDark ? const Color(0xFF111827) : Colors.white;
    final textColor  = isDark ? Colors.white : Colors.black87;
    final hintColor  = isDark ? Colors.white54 : Colors.black45;
    final iconColor  = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: iconColor),
        title: Text(
          'Account',
          style: TextStyle(color: textColor),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          children: [
            // PROFILE CARD
            _AccountCard(
              color: cardColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _displayNameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Full name',
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(Icons.person_outline, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone',
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(Icons.phone_outlined, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: _savingProfile ? null : _saveProfile,
                      child: _savingProfile
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // CHANGE EMAIL CARD
            _AccountCard(
              color: cardColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Change email',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _newEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'New email',
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(Icons.email_outlined, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailPasswordConfirmCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password to confirm',
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(Icons.lock_outline, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: _changingEmail ? null : _changeEmail,
                      child: _changingEmail
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text('Update email'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // CHANGE PASSWORD CARD
            _AccountCard(
              color: cardColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Change password',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _currentPassCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Current password',
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(Icons.lock_outline, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _newPassCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'New password',
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(Icons.lock_reset_outlined, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _confirmNewPassCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Confirm new password',
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(Icons.lock_outline, color: iconColor),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: _changingPassword ? null : _changePassword,
                      child: _changingPassword
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text('Update password'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class _AccountCard extends StatelessWidget {
  final Widget child;
  final Color color;

  const _AccountCard({
    required this.child,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            offset: const Offset(0, 12),
            color: Colors.black.withOpacity(0.20),
          ),
        ],
      ),
      child: child,
    );
  }
}
