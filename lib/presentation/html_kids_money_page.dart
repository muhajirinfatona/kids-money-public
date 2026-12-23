import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class HtmlKidsMoneyPage extends StatefulWidget {
  const HtmlKidsMoneyPage({super.key});

  @override
  State<HtmlKidsMoneyPage> createState() => _HtmlKidsMoneyPageState();
}

class _HtmlKidsMoneyPageState extends State<HtmlKidsMoneyPage> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFCFBF7))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
        ),
      )
      ..loadFlutterAsset('assets/web/kids_money.html');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFCFBF7),
        body: Stack(
          children: [
            SafeArea(child: WebViewWidget(controller: _controller)),
            if (_loading)
              const ColoredBox(
                color: Color(0xFFFCFBF7),
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF1B4F39)),
                ),
              ),
          ],
        ),
      );
}
