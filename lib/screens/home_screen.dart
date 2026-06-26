import 'package:flutter/material.dart';
import 'fttx_plans_screen.dart';
import 'aadhaar_appointment_screen.dart';
import 'solar_service_screen.dart';
import 'profile_screen.dart';
import 'my_tickets_screen.dart';
import 'requests_screen.dart';
import 'connections_screen.dart';
import '../core/local_storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = "User";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = LocalStorageService().getJson("user_profile");
      if (mounted && userData != null && userData['name'] != null) {
        setState(() {
          _userName = userData['name'].toString().split(' ')[0];
        });
      } else if (mounted && (userData == null || userData['name'] == null)) {
        setState(() {
          _userName = "User";
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Stack(
        children: [
          // Geometric Accents
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFF0055A4).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -50,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0xFF43938E).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          CustomScrollView(
            slivers: [
              // Custom Top App Bar
              SliverAppBar(
                expandedHeight: 160,
                floating: false,
                pinned: true,
                elevation: 0,
                backgroundColor: const Color(0xFF0055A4),
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                  title: const Text(
                    'BMG Services Portal',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: -0.5,
                    ),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF003366), Color(0xFF0055A4)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -30,
                          top: -20,
                          child: Icon(
                            Icons.wifi,
                            size: 180,
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          top: 55,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                _userName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                actions: [
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.account_circle_outlined, color: Colors.white, size: 28),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ProfileScreen()),
                          );
                        },
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade400,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF0055A4), width: 1.5),
                          ),
                          child: const Icon(Icons.check, size: 8, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                ],
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Government Authorized Services Section
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Government Authorized Services',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF333333),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // BSNL
                                Column(
                                  children: [
                                    Image.asset('assets/logo1.png', height: 35),
                                    const SizedBox(height: 4),
                                    const Text('BSNL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                  ],
                                ),
                                Container(width: 1, height: 30, color: Colors.grey.shade300),
                                // UIDAI
                                Column(
                                  children: [
                                    Image.asset('assets/aadhaar_logo.png', height: 35),
                                    const SizedBox(height: 4),
                                    const Text('UIDAI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                  ],
                                ),
                                Container(width: 1, height: 30, color: Colors.grey.shade300),
                                // Solar
                                Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.wb_sunny_rounded, color: Colors.orange, size: 28),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text('SOLAR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Verification Badges
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildBadge(Icons.verified_user_outlined, 'Govt Authorized', Colors.green),
                                _buildBadge(Icons.speed, 'Fast Service', Colors.green),
                                _buildBadge(Icons.security_outlined, 'Secure', Colors.green),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Track Status & My Bookings Buttons
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              Icons.search,
                              'Track Status',
                              const Color(0xFFE3F2FD),
                              const Color(0xFF0055A4),
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const RequestsScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              Icons.calendar_today_outlined,
                              'My Bookings',
                              const Color(0xFFE3F2FD),
                              const Color(0xFF0055A4),
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ConnectionsScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Service Cards
                      _buildServiceCard(
                        context,
                        'BSNL FTTH / Bharat Fiber',
                        'Official BSNL High-Speed Fiber\nInstallation within 24-48 hrs',
                        'assets/wifi_router.png',
                        'Get BSNL Connection',
                        const Color(0xFF0055A4),
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => FttxPlansScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildServiceCard(
                        context,
                        'Book Aadhaar Appointment',
                        'Government Aadhaar Services\nEasily schedule update or enrollment',
                        'assets/aadhaar_logo.png',
                        'Book Now',
                        const Color(0xFF673AB7),
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AadhaarAppointmentScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildServiceCard(
                        context,
                        'Book Solar Service',
                        'Govt Subsidy Available\nSave up to 80% electricity bill',
                        'assets/solar_banner_1.png',
                        'Get Quote',
                        const Color(0xFFFF9800),
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SolarServiceScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildServiceCard(
                        context,
                        'WiFi Support & Tickets',
                        'BSNL Fiber issues?\nRaise a ticket, track resolution',
                        'assets/support_ticket.png',
                        'Raise Ticket',
                        const Color(0xFF1565C0),
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const MyTicketsScreen()),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color bgColor, Color iconColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: iconColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, String title, String subtitle, String? imagePath, String buttonText, Color themeColor, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background Pattern/Gradient
            Positioned(
              right: -50,
              top: -50,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: themeColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  buttonText,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward_ios, size: 10, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: imagePath != null
                        ? Image.asset(imagePath, height: 100, fit: BoxFit.contain)
                        : Container(
                            height: 100,
                            alignment: Alignment.center,
                            child: Icon(Icons.support_agent_rounded,
                                size: 70, color: themeColor.withOpacity(0.3)),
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
