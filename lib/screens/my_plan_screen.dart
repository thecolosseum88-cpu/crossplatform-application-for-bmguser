import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/api_client.dart';
import '../models/connection_model.dart';
import '../models/category_model.dart';
import '../services/connection_service.dart';
import '../services/ticket_service.dart';
import 'change_plan_screen.dart';

class MyPlanScreen extends StatefulWidget {
  final String title;
  const MyPlanScreen({super.key, this.title = 'My Plan'});

  @override
  State<MyPlanScreen> createState() => _MyPlanScreenState();
}

class _MyPlanScreenState extends State<MyPlanScreen> {
  final ConnectionService _connectionService = ConnectionService(ApiClient());
  List<ConnectionModel> _connections = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchConnections();
  }

  Future<void> _fetchConnections() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final result = await _connectionService.getConnectionsForUser();
      setState(() {
        _connections = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to load plan data. ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // The items to show in the grid
    final List<Map<String, dynamic>> planOptions = [
      {'title': 'Change Plan', 'icon': Icons.swap_horiz},
      {'title': 'Request/Complain', 'icon': Icons.badge},
      {'title': 'Ticket Status', 'icon': Icons.support_agent},
      {'title': 'My Tickets', 'icon': Icons.assignment},
      {'title': 'Buy New Connection', 'icon': Icons.shopping_cart},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FB), // Light bluish-grey background
      appBar: AppBar(
        title: Text('Plan'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _fetchConnections,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (_connections.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('No active plan available yet.'),
              ),

            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 1.0, // Square cards
                ),
                itemCount: planOptions.length,
                itemBuilder: (context, index) {
                  final option = planOptions[index];
                  return _buildOptionCard(
                    context,
                    title: option['title'],
                    icon: option['icon'],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () {
        if (title == 'Bills') {
        } else if (title == 'Change Plan') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChangePlanScreen()),
          );
        } else if (title == 'Current Plan') {
          _showCurrentPlanDetails(context);
        } else if (title == 'Buy New Connection') {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        } else if (title == 'Request/Complain') {
          Navigator.pushNamed(context, '/my_tickets');
        } else if (title == 'Ticket Status' || title == 'Track Complaints/Request') {
          Navigator.pushNamed(context, '/my_tickets');
        } else if (title == 'My Tickets') {
          Navigator.pushNamed(context, '/my_tickets');
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Tapped on $title')));
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFCF8FF), // Very subtle pinkish-purple hint
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 42,
              color: const Color(
                0xFF6246EA,
              ), // Vibrant purple-blue based on image
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrentPlanDetails(BuildContext context) {
    // ... (existing code remains same)
    final Map<String, dynamic> plan = {
      'name': 'Gold Fiber 100Mbps',
      'speed': 'Up to 100 Mbps',
      'data Limit': 'Unlimited',
      'billStatus': 'Unpaid', // 'Paid' or 'Unpaid'
      'billAmount': '1200',
      'color': Colors.orange,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Current Active Plan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Plan Name', plan['name']),
              const SizedBox(height: 12),
              _buildDetailRow('Speed', plan['speed']),
              const SizedBox(height: 12),
              _buildDetailRow('Data Limit', plan['data Limit']),
              const SizedBox(height: 12),
              _buildDetailRow(
                'Bill Status',
                plan['billStatus'],
                valueColor: plan['billStatus'] == 'Paid'
                    ? Colors.green
                    : Colors.red,
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                'Bill Amount',
                plan['billStatus'] == 'Paid' ? '0' : plan['billAmount'],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6246EA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
