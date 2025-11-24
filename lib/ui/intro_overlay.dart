import 'package:flutter/material.dart';
import 'studio_layout.dart';

class IntroOverlay extends StatefulWidget {
  const IntroOverlay({super.key});

  @override
  State<IntroOverlay> createState() => _IntroOverlayState();
}

class _IntroOverlayState extends State<IntroOverlay> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      "icon": Icons.grain,
      "title": "PIXEL FORGE",
      "desc": "High-performance native image processing engine."
    },
    {
      "icon": Icons.transform,
      "title": "GEOMETRY",
      "desc": "Rotate, Zoom, Shear, and Move pixels with mathematical precision."
    },
    {
      "icon": Icons.palette,
      "title": "COLOR MATH",
      "desc": "Manipulate bits, apply Gamma correction, and Logarithmic scaling."
    },
    {
      "icon": Icons.blur_on,
      "title": "CONVOLUTION",
      "desc": "Apply Box, Pyramid, Cone, and Circular filters instantly."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF000000), Color(0xFF1A1A2E)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Content
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _slides.length,
                  itemBuilder: (ctx, i) => _buildSlide(_slides[i]),
                ),
              ),

              // Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? Colors.cyanAccent : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Action Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.cyanAccent,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      if (_currentPage < _slides.length - 1) {
                        _pageCtrl.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.ease);
                      } else {
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StudioLayout()));
                      }
                    },
                    child: Text(
                      _currentPage == _slides.length - 1 ? "ENTER WORKSPACE" : "NEXT",
                      style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlide(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(data['icon'], size: 100, color: Colors.cyanAccent),
          const SizedBox(height: 40),
          Text(
            data['title'],
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 3),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            data['desc'],
            style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}