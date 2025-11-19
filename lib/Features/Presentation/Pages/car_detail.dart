import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../Car/Services/auth_service.dart';
import '../Widgets/login_required_popup.dart';
import 'auth_pages.dart';

class CarDetailPage extends StatefulWidget {
  final String title;
  final String url;

  const CarDetailPage({
    super.key,
    required this.title,
    required this.url,
  });

  @override
  State<CarDetailPage> createState() => _CarDetailPageState();
}

class _CarDetailPageState extends State<CarDetailPage> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            setState(() => _loading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onRentPressed,
        icon: const Icon(Icons.directions_car),
        label: const Text('Thuê'),
      ),
    );
  }

  Future<void> _onRentPressed() async {
    final user = AuthService.currentUser;
    final isGuest = user == null || user.isAnonymous;

    if (isGuest) {
      final goLogin = await showLoginRequiredPopup(context);

      if (!mounted) return;

      if (goLogin == true) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginPage(),
          ),
        );
        // _onRentPressed();
      }

      return;
    }

    // 👇 Đã login → hiện popup xác nhận thuê xe
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Thuê xe: ${widget.title}'),
          content: const Text(
            'Xác nhận muốn tạo đơn thuê xe này?\n'
                '(Sau này bạn có thể thay bằng form chọn thời gian, địa điểm...)',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                // TODO: Firebase tạo đơn thuê
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã tạo yêu cầu thuê xe (demo)')),
                );
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
  }
}
