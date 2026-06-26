import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../models/lead_model.dart';
import '../models/plan_model.dart';
import '../services/lead_service.dart';
import '../core/api_client.dart';
import '../core/api_endpoints.dart';
import '../core/local_storage_service.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late final LeadService _leadService;
  List<LeadModel> _leads = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _leadService = LeadService(ApiClient());
    _fetchLeads();
  }

  Future<void> _fetchLeads() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final userData = LocalStorageService().getJson("user_profile");
      final String? userPhone = userData?['phone']?.toString();

      final result = await _leadService.getLeads(limit: 100);
      List<LeadModel> fetchedLeads = result['leads'] as List<LeadModel>;

      // Strictly filter locally to ensure no other users' leads are shown
      if (userPhone != null && userPhone.isNotEmpty) {
        final normalizedUserPhone = userPhone.replaceAll(RegExp(r'\D'), '');
        final userPhoneLast10 = normalizedUserPhone.length >= 10 
            ? normalizedUserPhone.substring(normalizedUserPhone.length - 10) 
            : normalizedUserPhone;

        fetchedLeads = fetchedLeads.where((lead) {
          final normalizedLeadPhone = lead.phone.replaceAll(RegExp(r'\D'), '');
          final leadPhoneLast10 = normalizedLeadPhone.length >= 10 
              ? normalizedLeadPhone.substring(normalizedLeadPhone.length - 10) 
              : normalizedLeadPhone;
          return leadPhoneLast10 == userPhoneLast10;
        }).toList();
      }

      setState(() {
        _leads = fetchedLeads;
        _isLoading = false;
      });
    } catch (e) {
      String msg = e.toString();
      if (e is DioException) {
        msg = 'Connection Error: ${e.message}';
        if (e.response != null) {
          msg += '\nStatus: ${e.response?.statusCode}\nBody: ${e.response?.data}';
        }
      }
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load requests. $msg';
      });
    }
  }

  Future<PlanModel?> _fetchPlanDetails(String planId) async {
    try {
      final response = await ApiClient().dio.get(ApiEndpoints.plan(planId));
      final data = response.data;
      if (data is Map && data['data'] != null) {
        return PlanModel.fromJson(data['data']);
      } else if (data is Map && data['_id'] != null) {
        return PlanModel.fromJson(data as Map<String, dynamic>);
      }
    } catch (_) {}
    return null;
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'NEW':
        return Colors.blue;
      case 'APPROVED':
        return Colors.green;
      case 'PROCESSING':
        return Colors.orange;
      case 'ACTIVE':
        return Colors.purple;
      case 'SUSPENDED':
        return Colors.red;
      default:
        return Colors.grey;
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
                    : _errorMessage != null
                        ? SliverToBoxAdapter(child: _buildErrorWidget())
                        : _leads.isEmpty
                            ? SliverToBoxAdapter(child: _buildEmptyWidget())
                            : SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) => Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                    child: _buildLeadCard(context, _leads[index]),
                                  ),
                                  childCount: _leads.length,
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
                        'My Service Requests',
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
                      onPressed: _fetchLeads,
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

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 48),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchLeads,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.blue),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.white.withOpacity(0.6)),
          const SizedBox(height: 16),
          Text('No requests found', style: TextStyle(fontSize: 18, color: Colors.white.withOpacity(0.8))),
        ],
      ),
    );
  }

  Widget _buildLeadCard(BuildContext context, LeadModel lead) {
    final statusColor = _getStatusColor(lead.status);
    final formattedDate = lead.createdAt != null
        ? DateFormat('dd MMM yyyy').format(lead.createdAt!)
        : 'Unknown Date';

    return InkWell(
      onTap: () => _showLeadDetails(context, lead),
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: statusColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'REQ-${lead.id.length >= 4 ? lead.id.substring(lead.id.length - 4).toUpperCase() : lead.id.toUpperCase()}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: statusColor,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                lead.status,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'New Connection Request',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'For ${lead.name} · ${lead.locality}, ${lead.city}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 14, color: Colors.grey[400]),
                            const SizedBox(width: 4),
                            Text(
                              'Raised on: $formattedDate',
                              style: TextStyle(color: Colors.grey[400], fontSize: 12),
                            ),
                            const Spacer(),
                            Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey[400]),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLeadDetails(BuildContext context, LeadModel lead) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LeadDetailSheet(
        lead: lead,
        getStatusColor: _getStatusColor,
        fetchPlanDetails: lead.planId != null ? () => _fetchPlanDetails(lead.planId!) : null,
      ),
    );
  }
}

class _LeadDetailSheet extends StatefulWidget {
  final LeadModel lead;
  final Color Function(String) getStatusColor;
  final Future<PlanModel?> Function()? fetchPlanDetails;

  const _LeadDetailSheet({
    required this.lead,
    required this.getStatusColor,
    this.fetchPlanDetails,
  });

  @override
  State<_LeadDetailSheet> createState() => _LeadDetailSheetState();
}

class _LeadDetailSheetState extends State<_LeadDetailSheet> {
  PlanModel? _plan;
  bool _loadingPlan = false;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    if (widget.fetchPlanDetails == null) return;
    setState(() => _loadingPlan = true);
    final plan = await widget.fetchPlanDetails!();
    if (mounted) setState(() { _plan = plan; _loadingPlan = false; });
  }

  @override
  Widget build(BuildContext context) {
    final lead = widget.lead;
    final statusColor = widget.getStatusColor(lead.status);
    final formattedDate = lead.createdAt != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(lead.createdAt!)
        : 'Unknown Date';

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Container(
            color: const Color(0xFFF4F5FB),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40, height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Request Details',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(lead.status,
                                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 8),
                            Text('REQ-${lead.id.length >= 4 ? lead.id.substring(lead.id.length - 4).toUpperCase() : lead.id.toUpperCase()}',
                              style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Plan Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _loadingPlan
                        ? Container(
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(child: CircularProgressIndicator()),
                          )
                        : _plan != null
                            ? _buildPlanCard(_plan!)
                            : _buildNoPlanCard(lead.planId),
                  ),
                  const SizedBox(height: 12),

                  // Customer Info
                  _buildSection('Customer Info', [
                    _buildDetailRow('Name', lead.name),
                    _buildDetailRow('Phone', lead.phone),
                    _buildDetailRow('Email', lead.email.isNotEmpty ? lead.email : 'N/A'),
                    _buildDetailRow('Raised on', formattedDate),
                  ]),
                  const SizedBox(height: 12),

                  // Installation Address
                  _buildSection('Installation Address', [
                    _buildDetailRow('Apartment', lead.apartment.isEmpty ? 'N/A' : lead.apartment),
                    _buildDetailRow('Street', lead.street),
                    _buildDetailRow('Locality', lead.locality),
                    if (lead.landmark.isNotEmpty) _buildDetailRow('Landmark', lead.landmark),
                    _buildDetailRow('City', lead.city),
                    _buildDetailRow('State', lead.state),
                    _buildDetailRow('Pincode', lead.pincode),
                  ]),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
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
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.speed, size: 14, color: Colors.blueAccent),
                        const SizedBox(width: 4),
                        Text('${plan.speedMbps.toInt()} Mbps',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blueAccent)),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '₹${plan.amount.toInt()}/${plan.durationDays} days',
                  style: const TextStyle(
                    color: Color(0xFF16A34A),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          if (plan.unlimitedCalls || plan.iftv || plan.dataLimitGB > 0 || plan.ottProviders.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Plan Features',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (plan.speedMbps > 0)
                  _featureChip('${plan.speedMbps.toInt()} Mbps High Speed'),
                if (plan.durationDays > 0)
                  _featureChip('Validity: ${plan.durationDays} Days'),
                if (plan.dataLimitGB > 0)
                  _featureChip('Data: ${plan.dataLimitGB} GB'),
                if (plan.unlimitedCalls)
                  _featureChip('Unlimited Voice Calls'),
                if (plan.iftv)
                  _featureChip('IFTV Subscription Included'),
                ...plan.ottProviders.map((o) => _featureChip('OTT: $o')),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _featureChip(String label) {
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

  Widget _buildNoPlanCard(String? planId) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi, color: Colors.blueAccent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Plan Details',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                if (planId != null)
                  Text('ID: $planId',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
              style: TextStyle(fontSize: 13, color: Colors.grey[500])),
          ),
          Expanded(
            child: Text(value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          ),
        ],
      ),
    );
  }
}
