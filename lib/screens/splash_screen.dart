import 'package:flutter/material.dart';
import 'signin_screen.dart';
import 'home_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/local_storage_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Delay for aesthetic splash effect
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    const storage = FlutterSecureStorage();
    final token = await storage.read(key: "token");
    final localStorage = LocalStorageService();
    // Also check session flag as fallback (for OTP logins where backend may not return token)
    final isLoggedIn = localStorage.getBool("is_logged_in") ?? false;
    
    String nextRoute = '/signin';
    
    if (token != null || isLoggedIn) {
      final userData = localStorage.getJson("user_profile");
      if (userData != null && userData['role'] == 'STAFF') {
        nextRoute = '/dashboard';
      } else {
        nextRoute = '/home';
      }
    }

    if (mounted) {
      Navigator.pushReplacementNamed(context, nextRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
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
                color: const Color(0xFF0055A4).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFF43938E).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Subtle Pattern or Overlay if needed
          // Content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Container with subtle shadow
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/logo1.png',
                  height: 120,
                ),
              ),
              const SizedBox(height: 32),
              // App Title Text
              const Text(
                'BSNL FTTH',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0055A4), // Deep BSNL Blue
                  letterSpacing: 1.2,
                ),
              ),
              const Text(
                'Solar & Aadhaar Services',
                style: TextStyle(
                  fontSize: 20,
                  color: Color(0xFF555555),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 64),
              // Subtle Loading Indicator
              const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0055A4)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
