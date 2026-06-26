import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/connection_model.dart';
import '../models/plan_model.dart';
import '../services/connection_service.dart';
import '../core/api_client.dart';
import '../core/api_endpoints.dart';

class ConnectionsScreen extends StatefulWidget {
  const ConnectionsScreen({super.key});

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen> {
  late final ConnectionService _service;
  List<ConnectionModel> _connections = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = ConnectionService(ApiClient());
    _loadConnections();
  }

  Future<void> _loadConnections() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _service.getConnectionsForUser();
      setState(() {
        _connections = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return Colors.green;
      case 'SUSPENDED':
        return Colors.red;
      case 'PENDING':
        return Colors.orange;
      case 'EXPIRED':
        return Colors.grey;
      default:
        return Colors.blueAccent;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return Icons.wifi;
      case 'SUSPENDED':
        return Icons.wifi_off;
      case 'PENDING':
        return Icons.hourglass_top;
      case 'EXPIRED':
        return Icons.wifi_off;
      default:
        return Icons.wifi;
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
          
          CustomScrollView(
            slivers: [
              // Top Header Space
              SliverToBoxAdapter(child: SizedBox(height: 120)),

              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                sliver: _isLoading
                    ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator(color: Colors.white)))
                    : _error != null
                        ? SliverToBoxAdapter(child: _buildError())
                        : _connections.isEmpty
                            ? SliverToBoxAdapter(child: _buildEmpty())
                            : SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, i) => Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                    child: _buildCard(_connections[i]),
                                  ),
                                  childCount: _connections.length,
                                ),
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
                  colors: [Color(0xFF003366), Color(0xFF0055A4)],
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
                        'My Connections',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: _loadConnections,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(ConnectionModel c) {
    final color = _statusColor(c.status);

    return InkWell(
      onTap: () => _showDetails(context, c),
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(width: 5, height: 70, color: color),
              const SizedBox(width: 12),

              /// MAIN CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// TOP ROW
                    Row(
                      children: [
                        Icon(_statusIcon(c.status), color: color, size: 20),
                        const SizedBox(width: 8),

                        /// NAME + PLAN
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Color(0xFF1E3A5F),
                                ),
                              ),
                              if (c.planName != null)
                                Text(
                                  c.planName!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                            ],
                          ),
                        ),

                        /// STATUS
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            c.status,
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    /// LOCATION
                    if (c.city != null)
                      Text(
                        [
                          c.locality,
                          c.city,
                        ].where((e) => e != null && e.isNotEmpty).join(', '),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),

                    /// EXPIRY
                    if (c.expiryDate != null)
                      Text(
                        'Expires: ${DateFormat('dd MMM yyyy').format(c.expiryDate!)}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, ConnectionModel c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _ConnectionDetailSheet(connection: c, statusColor: _statusColor),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 64, color: Colors.red),
          const SizedBox(height: 12),
          const Text('Failed to load connections'),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _loadConnections,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(child: Text('No connections found'));
  }
}

/// =====================
/// BOTTOM SHEET FIXED
/// =====================

class _ConnectionDetailSheet extends StatefulWidget {
  final ConnectionModel connection;
  final Color Function(String) statusColor;

  const _ConnectionDetailSheet({
    required this.connection,
    required this.statusColor,
  });

  @override
  State<_ConnectionDetailSheet> createState() => _ConnectionDetailSheetState();
}

class _ConnectionDetailSheetState extends State<_ConnectionDetailSheet> {
  PlanModel? _plan;
  bool _loadingPlan = false;

  @override
  void initState() {
    super.initState();
    if (widget.connection.plan == null && widget.connection.planId != null) {
      _fetchPlan(widget.connection.planId!);
    } else {
      _plan = widget.connection.plan;
    }
  }

  Future<void> _fetchPlan(String id) async {
    setState(() => _loadingPlan = true);
    try {
      final res = await ApiClient().dio.get(ApiEndpoints.plan(id));
      final data = res.data;

      if (data['data'] != null) {
        _plan = PlanModel.fromJson(data['data']);
      } else {
        _plan = PlanModel.fromJson(data);
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingPlan = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.connection;
    final color = widget.statusColor(c.status);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, controller) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Container(
            color: const Color(0xFFF4F5FB),
            child: SafeArea(
              top: false,
              child: CustomScrollView(
                controller: controller,
                slivers: [
                  SliverToBoxAdapter(child: _buildHeader(c, color)),

                  // Plan Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: _loadingPlan
                          ? _loadingCard()
                          : _plan != null
                              ? _buildPlanCard(_plan!)
                              : c.planName != null
                                  ? _buildMinimalPlanCard(c.planName!, c.speedMbps)
                                  : const SizedBox.shrink(),
                    ),
                  ),

                  // Connection Info
                  SliverToBoxAdapter(
                    child: _section('Connection Info', [
                      _row('Name', c.name),
                      _row('Phone', c.phone),
                      _row('Status', c.status, valueColor: color),
                      if (c.connectionDate != null)
                        _row('Started on', DateFormat('dd MMM yyyy').format(c.connectionDate!)),
                      if (c.expiryDate != null)
                        _row('Expires on', DateFormat('dd MMM yyyy').format(c.expiryDate!)),
                    ]),
                  ),

                  // Address Section
                  if (c.displayAddress != 'No address available')
                    SliverToBoxAdapter(
                      child: _section('Address', [
                         _row('Address', c.displayAddress),
                         if (c.pincode != null) _row('Pincode', c.pincode!),
                      ]),
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ConnectionModel c, Color color) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Connection Details',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(c.status,
                      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(PlanModel plan) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.wifi, color: Colors.blue, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.name,
                      style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E3A5F))),
                    Row(children: [
                      const Icon(Icons.speed, size: 14, color: Colors.blueAccent),
                      const SizedBox(width: 4),
                      Text('${plan.speedMbps.toInt()} Mbps',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blueAccent)),
                    ]),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('₹${plan.amount.toInt()}/${plan.durationDays} days',
                  style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ],
          ),
          if (plan.unlimitedCalls || plan.iftv || plan.dataLimitGB > 0 || plan.ottProviders.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Plan Features',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [
                if (plan.durationDays > 0) _chip('Validity: ${plan.durationDays} Days'),
                if (plan.dataLimitGB > 0)
                  _chip('Data: ${plan.dataLimitGB} GB'),
                if (plan.unlimitedCalls) _chip('Unlimited Calls'),
                if (plan.iftv) _chip('IFTV Included'),
                ...plan.ottProviders.map((o) => _chip('OTT: $o')),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMinimalPlanCard(String name, double? speed) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi, color: Colors.blueAccent, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              if (speed != null)
                Text('${speed.toInt()} Mbps',
                  style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 12, color: Color(0xFF22C55E)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF1E3A5F))),
        ],
      ),
    );
  }

  Widget _loadingCard() {
    return Container(
      height: 100,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E3A5F))),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[500])),
          ),
          Expanded(
            child: Text(value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black87,
              )),
          ),
        ],
      ),
    );
  }
}
