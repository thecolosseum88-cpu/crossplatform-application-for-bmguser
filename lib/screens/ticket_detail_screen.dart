import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ticket_model.dart';
import '../services/ticket_service.dart';
import '../core/api_client.dart';

class TicketDetailScreen extends StatefulWidget {
  final TicketModel ticket;
  final List<IssueCategory> categories;

  const TicketDetailScreen({
    super.key,
    required this.ticket,
    required this.categories,
  });

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final TicketService _service = TicketService(apiClient: ApiClient());
  TicketStatusDetail? _statusDetail;
  bool _isLoadingStatus = true;

  @override
  void initState() {
    super.initState();
    _fetchStatus();
  }

  Future<void> _fetchStatus() async {
    try {
      final detail = await _service.getTicketStatus(widget.ticket.id);
      if (mounted) setState(() { _statusDetail = detail; _isLoadingStatus = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoadingStatus = false);
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open': case 'new': return const Color(0xFF0055A4);
      case 'in-progress': case 'in_progress': case 'inprogress': return Colors.orange;
      case 'resolved': return Colors.green;
      case 'closed': return Colors.grey;
      default: return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'open': case 'new': return 'Open';
      case 'in-progress': case 'in_progress': case 'inprogress': return 'In Progress';
      case 'resolved': return 'Resolved';
      case 'closed': return 'Closed';
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    final catName = ticket.getCategoryName(widget.categories);
    final subCatName = ticket.getSubcategoryName(widget.categories);
    final currentStatus = _statusDetail?.status ?? ticket.status;
    final statusColor = _statusColor(currentStatus);
    final createdDate = ticket.createdAt != null ? DateFormat('d MMMM yyyy, hh:mm a').format(ticket.createdAt!) : 'N/A';
    final updatedDate = ticket.updatedAt != null ? DateFormat('d MMMM yyyy, hh:mm a').format(ticket.updatedAt!) : 'N/A';

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F8),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
          ),
          child: Column(
            children: [
              Row(children: [
                Expanded(child: Container(height: 4, color: const Color(0xFFFF9933))),
                Expanded(child: Container(height: 4, color: Colors.white)),
                Expanded(child: Container(height: 4, color: const Color(0xFF128807))),
              ]),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF003366), size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      const Text('Ticket Details',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF003366))),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Color(0xFF003366)),
                        onPressed: _fetchStatus,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: _isLoadingStatus
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: statusColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(_statusLabel(currentStatus),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                            const SizedBox(width: 10),
                            Text(ticket.shortId,
                                style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        if (_statusDetail?.message != null && _statusDetail!.message!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.message_outlined, size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(_statusDetail!.message!,
                                    style: const TextStyle(fontSize: 13, color: Color(0xFF444444))),
                              ),
                            ],
                          ),
                        ],
                        if (_statusDetail?.assignedTo != null && _statusDetail!.assignedTo!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.support_agent, size: 14, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text('Assigned to: ${_statusDetail!.assignedTo}',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 16),

            // Ticket Content
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFD1D5DB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TICKET DETAILS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF003366), letterSpacing: 1)),
                  const SizedBox(height: 4),
                  const Divider(color: Color(0xFFFF9933), thickness: 2),
                  const SizedBox(height: 16),

                  Text(ticket.title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 16),
                  const Text('DESCRIPTION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(ticket.description, style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF444444))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Info Panel
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFD1D5DB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TICKET INFORMATION',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF003366), letterSpacing: 1)),
                  const SizedBox(height: 4),
                  const Divider(color: Color(0xFFFF9933), thickness: 2),
                  const SizedBox(height: 12),
                  _infoRow(Icons.category_outlined, 'Category', catName),
                  _infoRow(Icons.subdirectory_arrow_right, 'Issue Type', subCatName.isNotEmpty ? subCatName : 'N/A'),
                  _infoRow(Icons.calendar_today_outlined, 'Created', createdDate),
                  _infoRow(Icons.update, 'Last Updated', updatedDate),
                  const Divider(),
                  _infoRow(Icons.tag, 'Full Ticket ID', ticket.id, small: true),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, {bool small = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF003366)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                      fontSize: small ? 11 : 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A2E),
                      fontFamily: small ? 'monospace' : null,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
