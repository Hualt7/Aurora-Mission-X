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
      backgroundColor: const Color(0xFF0A0F1A),
      body: SafeArea(
        child: Column(
          children: [
            // Stylish header with gradient
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0A0F1A),
                    const Color(0xFF0A0F1A).withOpacity(0.8),
                  ],
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x660A0F1A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF00E0FF).withOpacity(0.4),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back,
                            color: Color(0xFF00E0FF),
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'BACK',
                            style: TextStyle(
                              color: Color(0xFF00E0FF),
                              fontFamily: 'Orbitron',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFF00E0FF),
                          Color(0xFF00B8CC),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'WATCH AI LEARN',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content area with smooth loading
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF00E0FF).withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E0FF).withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _error
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: const Color(0xFF00E0FF),
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Unable to load RL Demo',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontFamily: 'Orbitron',
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Check your installation',
                                style: TextStyle(
                                  color: Colors.white38,
                                  fontFamily: 'Orbitron',
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      : (_html == null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF00E0FF),
                                        width: 3,
                                      ),
                                    ),
                                    child: const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: CircularProgressIndicator(
                                        color: Color(0xFF00E0FF),
                                        strokeWidth: 3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Initializing AI Training...',
                                    style: TextStyle(
                                      color: Color(0xFF00E0FF),
                                      fontFamily: 'Orbitron',
                                      fontSize: 14,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : WebViewWidget(controller: _controller)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


