import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ticket_model.dart';
import '../services/ticket_service.dart';
import '../core/api_client.dart';
import '../core/local_storage_service.dart';
import 'create_ticket_screen.dart';
import 'ticket_detail_screen.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  final TicketService _ticketService = TicketService(apiClient: ApiClient());
  List<TicketModel> _tickets = [];
  List<TicketModel> _filtered = [];
  List<IssueCategory> _categories = [];
  bool _isLoading = true;
  String? _error;
  String _statusFilter = 'All';
  String _searchTerm = '';

  final List<String> _filters = ['All', 'Open', 'In Progress', 'Resolved', 'Closed'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final results = await Future.wait([
        _ticketService.getMyTickets(),
        _ticketService.getIssueCategories(),
      ]);
      if (mounted) {
        List<TicketModel> allTickets = results[0] as List<TicketModel>;

        // CLIENT-SIDE SAFETY FILTER: Only show tickets belonging to the logged-in user
        final userData = LocalStorageService().getJson("user_profile");
        final myUserId = userData?['_id']?.toString() ?? userData?['id']?.toString();
        if (myUserId != null && myUserId.isNotEmpty) {
          allTickets = allTickets.where((t) {
            final ticketUserId = t.userId?.toString() ?? '';
            // If ticket has no userId field, show it (assume it's the user's own)
            return ticketUserId.isEmpty || ticketUserId == myUserId;
          }).toList();
        }

        setState(() {
          _tickets = allTickets;
          _categories = results[1] as List<IssueCategory>;
          _isLoading = false;
        });
        _applyFilters();
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = e.toString(); });
    }
  }

  void _applyFilters() {
    List<TicketModel> result = List.from(_tickets);
    if (_statusFilter != 'All') {
      result = result.where((t) {
        final label = t.statusLabel.toLowerCase();
        return label == _statusFilter.toLowerCase();
      }).toList();
    }
    if (_searchTerm.isNotEmpty) {
      result = result.where((t) {
        return t.title.toLowerCase().contains(_searchTerm.toLowerCase()) ||
            t.id.toLowerCase().contains(_searchTerm.toLowerCase());
      }).toList();
    }
    setState(() => _filtered = result);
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

  @override
  Widget build(BuildContext context) {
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
                      const Text('Support Tickets',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF003366))),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Color(0xFF003366)),
                        onPressed: _loadData,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(
            builder: (_) => CreateTicketScreen(categories: _categories),
          ));
          _loadData();
        },
        backgroundColor: const Color(0xFF003366),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Ticket', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF003366)))
          : _error != null
              ? _buildError()
              : Column(
                  children: [
                    _buildSearchAndFilter(),
                    Expanded(
                      child: _filtered.isEmpty
                          ? _buildEmpty()
                          : RefreshIndicator(
                              onRefresh: _loadData,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _filtered.length,
                                itemBuilder: (ctx, i) => _buildTicketCard(_filtered[i]),
                              ),
                            ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search by title or ticket ID...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF003366)),
              filled: true,
              fillColor: const Color(0xFFF2F5F8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
            onChanged: (v) { _searchTerm = v; _applyFilters(); },
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = _filters[i];
                final selected = _statusFilter == f;
                return GestureDetector(
                  onTap: () { setState(() => _statusFilter = f); _applyFilters(); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF003366) : const Color(0xFFF2F5F8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(f,
                        style: TextStyle(
                          color: selected ? Colors.white : const Color(0xFF666666),
                          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        )),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTicketCard(TicketModel ticket) {
    final color = _statusColor(ticket.status);
    final date = ticket.createdAt != null ? DateFormat('d MMM yyyy').format(ticket.createdAt!) : 'N/A';
    final catName = ticket.getCategoryName(_categories);
    final subCatName = ticket.getSubcategoryName(_categories);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => TicketDetailScreen(ticket: ticket, categories: _categories),
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(width: 5, color: color),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(ticket.shortId,
                                style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w600)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(ticket.statusLabel,
                                  style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(ticket.title,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(ticket.description,
                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.category_outlined, size: 12, color: Colors.grey[400]),
                            const SizedBox(width: 4),
                            Text(subCatName.isNotEmpty ? subCatName : catName,
                                style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                            const Spacer(),
                            Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey[400]),
                            const SizedBox(width: 4),
                            Text(date, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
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

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.confirmation_number_outlined, size: 72, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('No tickets found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF003366))),
          const SizedBox(height: 8),
          Text('Tap "+ New Ticket" to raise a support request', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 56),
            const SizedBox(height: 16),
            const Text('Could not load tickets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_error ?? '', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003366), foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
