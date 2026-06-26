import 'dart:async';
import 'package:flutter/material.dart';
import 'solar_inquiry_form_screen.dart';

class SolarServiceScreen extends StatefulWidget {
  const SolarServiceScreen({super.key});

  @override
  State<SolarServiceScreen> createState() => _SolarServiceScreenState();
}

class _SolarServiceScreenState extends State<SolarServiceScreen> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentPage = 0;

  // Replace these with your actual local asset paths
  final List<String> _bannerAssets = [
    'assets/solar_banner_1.png',
    'assets/solar_banner_2.png',
    'assets/solar_banner_3.png',
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(const Duration(milliseconds: 2500), (Timer timer) {
      if (_currentPage < _bannerAssets.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> solarBrands = [
      {
        'name': 'Tata Power',
        'tagline': 'India\'s most trusted solar brand',
        'colors': [const Color(0xFF0055A4), const Color(0xFF0077CC)],
        'icon': Icons.solar_power,
      },
      {
        'name': 'Waaree',
        'tagline': 'Leading panel manufacturer',
        'colors': [const Color(0xFF43938E), const Color(0xFF2D6A65)],
        'icon': Icons.energy_savings_leaf,
      },
      {
        'name': 'Vikram Solar',
        'tagline': 'High-efficiency modules',
        'colors': [const Color(0xFFF59E0B), const Color(0xFFD97706)],
        'icon': Icons.wb_sunny,
      },
      {
        'name': 'Adani Solar',
        'tagline': 'Top tier energy solutions',
        'colors': [const Color(0xFFEF4444), const Color(0xFFB91C1C)],
        'icon': Icons.electric_bolt,
      },
    ];

    return Scaffold(
      body: Stack(
        children: [
          // Premium Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Geometric Accent
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          
          CustomScrollView(
            slivers: [
              // Top Header Space
              SliverToBoxAdapter(child: SizedBox(height: 120)),

              // Banner Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Power Your Future',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose clean, renewable energy for your home.',
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 20),
                      
                      SizedBox(
                        height: 180,
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: _bannerAssets.length,
                                onPageChanged: (int page) {
                                  setState(() => _currentPage = page);
                                  _startAutoScroll();
                                },
                                itemBuilder: (context, index) {
                                  return Image.asset(
                                    _bannerAssets[index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: Colors.blue.shade100,
                                      child: const Center(child: Icon(Icons.solar_power, size: 50, color: Colors.blue)),
                                    ),
                                  );
                                },
                              ),
                            ),
                            // Page Indicators
                            Positioned(
                              bottom: 12.0,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  _bannerAssets.length,
                                  (index) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                    height: 6.0,
                                    width: _currentPage == index ? 20.0 : 6.0,
                                    decoration: BoxDecoration(
                                      color: _currentPage == index ? Colors.white : Colors.white.withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(3.0),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Brands Grid
              SliverPadding(
                padding: const EdgeInsets.all(20.0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final brand = solarBrands[index];
                    final List<Color> colors = brand['colors'];

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SolarInquiryFormScreen(brand: brand),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: colors),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(brand['icon'], size: 24, color: Colors.white),
                                ),
                                const Spacer(),
                                Text(
                                  brand['name'],
                                  style: const TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  brand['tagline'],
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 11,
                                    height: 1.2,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: colors[0].withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Enquire Now',
                                      style: TextStyle(
                                        color: colors[0],
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }, childCount: solarBrands.length),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
            ],
          ),
          
          // Fixed Header (Placed at the end of Stack for interactivity)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 120,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE65100), Color(0xFFF57C00)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Solar Solutions',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
