import 'package:flutter/material.dart';
import '../routes.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<Map<String, String>> _pages = [
    {
      'title': 'Foodia',
      'subtitle': 'Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore',
    },
    {
      'title': 'Foodia',
      'subtitle': 'Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore',
    },
    {
      'title': 'Foodia',
      'subtitle': 'Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore',
    },
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildIllustration(Size size, int index) {
    final assetMap = [
      'assets/images/shop.png',
      'assets/images/truck.png',
      'assets/images/delivery.png'
    ];
    final asset = assetMap[index % assetMap.length];
    // Responsive adjustments for phone vs tablet
    final bool isTablet = size.width >= 600;
    final double maxWidth = isTablet ? 720 : 420;
    final double maxHeight = isTablet ? 480 : 340;
    final double containerWidth = isTablet ? size.width * 0.6 : size.width * 0.78;
    final double containerHeight = isTablet ? size.height * 0.48 : size.height * 0.36;
    final double w = containerWidth > maxWidth ? maxWidth : containerWidth;
    final double h = containerHeight > maxHeight ? maxHeight : containerHeight;

    return Container(
      width: w,
      height: h,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: const Color.fromRGBO(0, 0, 0, 0.06), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: Image.asset(
            asset,
            width: w * 0.8,
            height: h * 0.72,
            fit: BoxFit.contain,
            errorBuilder: (ctx, e, s) => Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.fastfood, size: 80, color: Colors.orange),
                SizedBox(height: 8),
                Text('Illustration Placeholder', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final p = _pages[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: size.height * 0.02),
                      // Illustration (asset with transition animation)
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          double page = _controller.hasClients && _controller.page != null ? _controller.page! : _controller.initialPage.toDouble();
                          final double dist = (index - page);
                          final double opacity = (1 - dist.abs()).clamp(0.0, 1.0);
                          final double dx = dist * 40; // slide offset
                          return Opacity(
                            opacity: opacity,
                            child: Transform.translate(offset: Offset(dx, 0), child: child),
                          );
                        },
                        child: _buildIllustration(size, index),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                          (i) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page ? Colors.blue : Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        p['title']!,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2E3B5A)),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Text(
                          p['subtitle']!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    backgroundColor: Colors.lightBlue,
                  ),
                  child: const Text("LET'S ROCK"),
                  onPressed: () {
                    // If not last page, move to next, else navigate
                    if (_page < _pages.length - 1) {
                      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    } else {
                      Navigator.of(context).pushReplacementNamed(Routes.continueAs);
                    }
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
