import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';
import '../core/api_client.dart';
import '../core/local_storage_service.dart';
import 'connections_screen.dart';
import 'requests_screen.dart';
import 'edit_profile_screen.dart';
import 'my_plan_screen.dart';
import 'legal_document_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCachedProfile();
    _fetchProfile();
  }

  void _loadCachedProfile() {
    final cachedData = LocalStorageService().getJson("user_profile");
    if (cachedData != null) {
      setState(() {
        _user = UserModel.fromJson(cachedData);
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);
    final user = await _userService.getMe();
    if (mounted) {
      setState(() {
        _user = user;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: const Color(0xFF0055A4).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Header Gradient Background
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 250,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF003366), Color(0xFF0055A4)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetchProfile,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        // Custom Header
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'My Account',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.settings, color: Colors.white),
                                      onPressed: () {},
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 32),
                                
                                // Profile Card
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFF0055A4), Color(0xFF43938E)],
                                          ),
                                        ),
                                        child: const CircleAvatar(
                                          radius: 36,
                                          backgroundColor: Colors.white,
                                          child: Icon(Icons.person, size: 40, color: Color(0xFF0055A4)),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _user != null ? _user!.name : 'Customer',
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF1E293B),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _user?.phone ?? '+91 XXXXXXXXXX',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit_note, color: Color(0xFF0055A4)),
                                        onPressed: () async {
                                          final updated = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => EditProfileScreen(user: _user),
                                            ),
                                          );
                                          if (updated == true) _fetchProfile();
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Menu Section
                        SliverToBoxAdapter(
                          child: Container(
                            margin: const EdgeInsets.all(24),
                            padding: const EdgeInsets.symmetric(vertical: 12),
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
                            child: Column(
                              children: [
                                _buildMenuOption(
                                  context,
                                  icon: Icons.wifi,
                                  title: 'My Connections',
                                  subtitle: 'Manage your active services',
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ConnectionsScreen())),
                                ),
                                _buildMenuDivider(),
                                _buildMenuOption(
                                  context,
                                  icon: Icons.assignment_outlined,
                                  title: 'My Plans',
                                  subtitle: 'View active and previous plans',
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyPlanScreen())),
                                ),
                                _buildMenuDivider(),
                                _buildMenuOption(
                                  context,
                                  icon: Icons.history,
                                  title: 'Service Requests',
                                  subtitle: 'Track your support tickets',
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RequestsScreen())),
                                ),
                                _buildMenuDivider(),
                                _buildMenuOption(
                                  context,
                                  icon: Icons.gavel_outlined,
                                  title: 'Terms & Conditions',
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const LegalDocumentScreen(
                                          title: 'Terms & Conditions',
                                          isTermsAndConditions: true,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                _buildMenuDivider(),
                                _buildMenuOption(
                                  context,
                                  icon: Icons.security_outlined,
                                  title: 'Privacy Policy',
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const LegalDocumentScreen(
                                          title: 'Privacy Policy',
                                          isTermsAndConditions: false,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                _buildMenuDivider(),
                                _buildMenuOption(
                                  context,
                                  icon: Icons.logout_rounded,
                                  title: 'Log Out',
                                  textColor: Colors.red.shade700,
                                  iconColor: Colors.red.shade700,
                                  onTap: () => _showLogoutConfirmation(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (iconColor ?? const Color(0xFF0055A4)).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor ?? const Color(0xFF0055A4), size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: textColor ?? const Color(0xFF1E293B),
        ),
      ),
      subtitle: subtitle != null ? Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)) : null,
      trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFFCBD5E1), size: 14),
      onTap: onTap,
    );
  }

  Widget _buildMenuDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Divider(color: Colors.grey.shade100, height: 1),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to log out from BMG Mobile?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService(ApiClient()).logout();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/signin', (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0055A4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
