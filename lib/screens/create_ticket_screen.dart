import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/ticket_model.dart';
import '../services/ticket_service.dart';
import '../core/api_client.dart';

class CreateTicketScreen extends StatefulWidget {
  final List<IssueCategory> categories;
  const CreateTicketScreen({super.key, required this.categories});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final TicketService _service = TicketService(apiClient: ApiClient());

  IssueCategory? _selectedCategory;
  IssueSubcategory? _selectedSubcategory;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<Map<String, double>?> _captureLocation() async {
    try {
      // 1. Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack('Please enable GPS/Location services to raise a ticket.');
        return null;
      }

      // 2. Request and verify Location Permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnack('Location access is required to assign the nearest technician.');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnack('Location access is required. Please enable it in Settings.');
        return null;
      }

      // 3. Fetch current GPS coordinates
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10), // Increased to 10 seconds
        );
      } catch (e) {
        // Fallback: Try to get the last known position if current fetch times out
        position = await Geolocator.getLastKnownPosition();
      }

      if (position != null) {
        return {
          'lat': position.latitude,
          'lng': position.longitude,
        };
      } else {
        _showSnack('GPS signal weak. Please move to a clearer area and try again.');
      }
    } catch (e) {
      debugPrint('Location capture failed: $e');
      _showSnack('Unable to capture location. Please try again.');
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      _showSnack('Please select a category');
      return;
    }
    if (_selectedSubcategory == null) {
      _showSnack('Please select a sub category');
      return;
    }

    setState(() => _isSubmitting = true);

    // Capture user location - now MANDATORY
    final userLocation = await _captureLocation();

    // STOP submission if location is unavailable
    if (userLocation == null) {
      setState(() => _isSubmitting = false);
      return;
    }

    try {
      await _service.createTicket(
        title: _titleController.text.trim(),
        subcategoryId: _selectedSubcategory!.id,
        description: _descController.text.trim(),
        userLocation: userLocation,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket raised successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        await Future.delayed(const Duration(milliseconds: 1200));
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _showSnack(e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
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
                      const Text('Raise Support Ticket',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF003366))),
                      const Spacer(),
                      const SizedBox(width: 48),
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF003366),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.support_agent, color: Colors.white, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('New Support Request',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                          SizedBox(height: 2),
                          Text('For BSNL WiFi / Fiber related issues',
                              style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Form card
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
                    const SizedBox(height: 16),

                    // Title
                    _label('Ticket Title *'),
                    TextFormField(
                      controller: _titleController,
                      decoration: _inputDeco(Icons.title, 'e.g. WiFi not working'),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Category
                    _label('Issue Category *'),
                    DropdownButtonFormField<IssueCategory>(
                      decoration: _inputDeco(Icons.category, 'Select category'),
                      value: _selectedCategory,
                      items: widget.categories.map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.name),
                      )).toList(),
                      onChanged: (v) => setState(() {
                        _selectedCategory = v;
                        _selectedSubcategory = null; // reset subcategory
                      }),
                    ),
                    const SizedBox(height: 16),

                    // Sub Category
                    _label('Sub Category *'),
                    DropdownButtonFormField<IssueSubcategory>(
                      decoration: _inputDeco(Icons.subdirectory_arrow_right, 'Select sub category'),
                      value: _selectedSubcategory,
                      disabledHint: const Text('Select a category first',
                          style: TextStyle(color: Colors.grey, fontSize: 13)),
                      items: _selectedCategory == null
                          ? null
                          : _selectedCategory!.subcategories.map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.name),
                            )).toList(),
                      onChanged: _selectedCategory == null ? null : (v) => setState(() => _selectedSubcategory = v),
                    ),
                    const SizedBox(height: 16),

                    // Description
                    _label('Describe Your Issue *'),
                    TextFormField(
                      controller: _descController,
                      maxLines: 5,
                      decoration: _inputDeco(Icons.description, 'Provide a detailed description of your issue...'),
                      validator: (v) => v == null || v.trim().isEmpty ? 'Description is required' : null,
                    ),
                    const SizedBox(height: 28),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003366),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          elevation: 0,
                        ),
                        child: _isSubmitting
                            ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            : const Text('SUBMIT TICKET',
                                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 15)),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your ticket will be assigned to a support agent within 24 hours. You can track its status from the tickets list.',
                        style: TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
  );

  InputDecoration _inputDeco(IconData icon, String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
    prefixIcon: Icon(icon, size: 18, color: const Color(0xFF003366)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFFD1D5DB))),
    enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFFD1D5DB))),
    focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFF003366), width: 2)),
    filled: true,
    fillColor: Colors.white,
  );
}
