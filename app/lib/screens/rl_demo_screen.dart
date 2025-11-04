import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;

class RlDemoScreen extends StatefulWidget {
  const RlDemoScreen({super.key});

  @override
  State<RlDemoScreen> createState() => _RlDemoScreenState();
}

class _RlDemoScreenState extends State<RlDemoScreen> {
  late final WebViewController _controller;
  String? _html;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black);
    _loadHtml();
  }

  Future<void> _loadHtml() async {
    try {
      // Load the web demo bundled with the app
      final html = await rootBundle.loadString('web/rl_demo.html');
      setState(() => _html = html);
      await _controller.loadHtmlString(html);
    } catch (e) {
      setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: const Color(0xFF00E0FF),
        title: const Text(
          'Interactive RL Demo',
          style: TextStyle(fontFamily: 'Orbitron', letterSpacing: 1),
        ),
      ),
      body: _error
          ? const Center(
              child: Text(
                'Unable to load demo.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : (_html == null
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00E0FF)),
                )
              : WebViewWidget(controller: _controller)),
    );
  }
}


