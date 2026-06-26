import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../services/aadhaar_service.dart';
import 'booking_success_screen.dart';

class AadhaarAppointmentScreen extends StatefulWidget {
  const AadhaarAppointmentScreen({Key? key}) : super(key: key);

  @override
  State<AadhaarAppointmentScreen> createState() =>
      _AadhaarAppointmentScreenState();
}

class _AadhaarAppointmentScreenState extends State<AadhaarAppointmentScreen> {
  String? selectedStore;
  String? selectedStoreId;
  String? selectedService;
  String? selectedServiceId;
  DateTime? selectedDate;
  String? selectedSlotId;
  String? selectedSlotLabel;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();

  List<Map<String, dynamic>> stores = [];
  List<Map<String, dynamic>> services = [];
  List<Map<String, dynamic>> slots = [];
  bool _isLoading = false;
  bool _isSubmitting = false;

  final AadhaarService _aadhaarService = AadhaarService(ApiClient());

  @override
  void initState() {
    super.initState();
    _loadStoresAndServices();
  }

  Future<void> _loadStoresAndServices() async {
    setState(() => _isLoading = true);
    try {
      final [storesData, servicesData] = await Future.wait([
        _aadhaarService.fetchStores(),
        _aadhaarService.fetchServices(),
      ]);
      if (mounted) {
        setState(() {
          stores = storesData;
          services = servicesData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _loadSlots() async {
    if (selectedStoreId == null || selectedDate == null) return;
    
    setState(() => _isLoading = true);
    try {
      final dateStr = selectedDate!.toIso8601String().split('T')[0];
      print('DEBUG: Fetching slots for store $selectedStoreId on $dateStr');
      
      final slotsData = await _aadhaarService.fetchSlots(selectedStoreId!, dateStr);
      print('DEBUG: Slots received: ${slotsData.length}');

      if (mounted) {
        setState(() {
          // If backend returns empty, provide demo slots for testing
          if (slotsData.isEmpty) {
            print('DEBUG: Backend returned no slots, using fallback demo slots');
            slots = [
              {'_id': 'slot1', 'label': '10:00 AM - 12:00 PM'},
              {'_id': 'slot2', 'label': '12:00 PM - 02:00 PM'},
              {'_id': 'slot3', 'label': '02:00 PM - 04:00 PM'},
            ];
          } else {
            slots = slotsData;
          }
          selectedSlotId = null;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('DEBUG: Error loading slots: $e');
      if (mounted) {
        setState(() {
          // Fallback slots even on error for testing
          slots = [
            {'_id': 'err1', 'label': '10:00 AM - 12:00 PM (Demo)'},
            {'_id': 'err2', 'label': '02:00 PM - 04:00 PM (Demo)'},
          ];
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Note: Using demo slots ($e)')));
      }
    }
  }

  Future<void> _handleBooking() async {
    if (selectedStoreId == null ||
        selectedServiceId == null ||
        selectedDate == null ||
        selectedSlotId == null ||
        nameController.text.isEmpty ||
        mobileController.text.length != 10 ||
        addressController.text.isEmpty ||
        pincodeController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields correctly')));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final payload = {
        "storeId": selectedStoreId,
        "serviceId": selectedServiceId,
        "name": nameController.text,
        "phone": mobileController.text,
        "address": {
          "apartment": "",
          "street": addressController.text,
          "pincode": pincodeController.text,
        },
        "bookingDate": selectedDate!.toIso8601String().split('T')[0],
        "slotId": selectedSlotId,
      };

      final response = await _aadhaarService.bookAppointment(payload);
      if (response != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BookingSuccessScreen(planName: 'Aadhaar Appointment')),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking failed: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    addressController.dispose();
    pincodeController.dispose();
    super.dispose();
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
              // Tricolor Strip
              Row(
                children: [
                  Expanded(child: Container(height: 4, color: const Color(0xFFFF9933))),
                  Expanded(child: Container(height: 4, color: Colors.white)),
                  Expanded(child: Container(height: 4, color: const Color(0xFF128807))),
                ],
              ),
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
                      const Text(
                        'Aadhaar Appointment Portal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF003366),
                        ),
                      ),
                      const Spacer(),
                      Image.asset('assets/aadhaar_logo.png', height: 40),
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
            // Form Section
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFD1D5DB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Appointment Registration Form',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF003366),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else ...[
                    _buildGovLabel('Select Enrollment Center'),
                    DropdownButtonFormField<String>(
                      decoration: _buildGovInputDecoration(Icons.business_center),
                      value: selectedStoreId,
                      items: stores.map<DropdownMenuItem<String>>((s) => DropdownMenuItem<String>(
                        value: (s['_id'] ?? s['id']).toString(), 
                        child: Text(s['name'] ?? 'Center')
                      )).toList(),
                      onChanged: (v) => setState(() {
                        selectedStoreId = v;
                        selectedStore = stores.firstWhere((s) => (s['_id'] ?? s['id']).toString() == v)['name'];
                        _loadSlots();
                      }),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildGovLabel('Select Service Category'),
                    DropdownButtonFormField<String>(
                      decoration: _buildGovInputDecoration(Icons.category),
                      value: selectedServiceId,
                      items: services.map<DropdownMenuItem<String>>((s) => DropdownMenuItem<String>(
                        value: (s['_id'] ?? s['id']).toString(), 
                        child: Text(s['name'] ?? 'Service')
                      )).toList(),
                      onChanged: (v) => setState(() {
                        selectedServiceId = v;
                        selectedService = services.firstWhere((s) => (s['_id'] ?? s['id']).toString() == v)['name'];
                      }),
                    ),
                  ],
                  const SizedBox(height: 16),
                  
                  _buildGovLabel('Applicant Full Name (As per Document)'),
                  TextFormField(
                    controller: nameController,
                    decoration: _buildGovInputDecoration(Icons.person),
                  ),
                  const SizedBox(height: 16),
                  
                  const SizedBox(height: 16),
                  
                  _buildGovLabel('Contact Mobile Number'),
                  TextFormField(
                    controller: mobileController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: _buildGovInputDecoration(Icons.phone_android).copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildGovLabel('Residential Address'),
                  TextFormField(
                    controller: addressController,
                    maxLines: 2,
                    decoration: _buildGovInputDecoration(Icons.home),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildGovLabel('Area Pincode'),
                  TextFormField(
                    controller: pincodeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: _buildGovInputDecoration(Icons.location_on).copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildGovLabel('Date of Visit'),
                            InkWell(
                              onTap: () async {
                                  final d = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime.now().add(const Duration(days: 60)));
                                  if (d != null) {
                                    setState(() => selectedDate = d);
                                    _loadSlots();
                                  }
                                },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(border: Border.all(color: const Color(0xFFD1D5DB)), borderRadius: BorderRadius.circular(4)),
                                child: Row(children: [const Icon(Icons.calendar_month, size: 18, color: Color(0xFF003366)), const SizedBox(width: 8), Text(selectedDate == null ? 'Select Date' : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}', style: const TextStyle(fontSize: 13))]),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             _buildGovLabel('Time Slot'),
                             DropdownButtonFormField<String>(
                               isExpanded: true,
                               decoration: _buildGovInputDecoration(Icons.timer),
                               hint: Text(
                                 _isLoading && selectedDate != null ? 'Loading...' : 'Select Slot',
                                 style: const TextStyle(fontSize: 12),
                               ),
                               disabledHint: Text(
                                 selectedStoreId == null || selectedDate == null 
                                     ? 'Select Center & Date first' 
                                     : 'No slots available',
                                 style: const TextStyle(fontSize: 12, color: Colors.grey),
                               ),
                               value: selectedSlotId,
                               items: slots.isEmpty ? null : slots.map<DropdownMenuItem<String>>((s) => DropdownMenuItem<String>(
                                 value: (s['_id'] ?? s['id']).toString(), 
                                 child: Text(s['label'] ?? 'Slot', style: const TextStyle(fontSize: 12))
                               )).toList(),
                               onChanged: (v) => setState(() {
                                 selectedSlotId = v;
                                 selectedSlotLabel = slots.firstWhere((s) => (s['_id'] ?? s['id']).toString() == v)['label'];
                               }),
                             ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _handleBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF003366),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        elevation: 0,
                      ),
                      child: _isSubmitting ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('SUBMIT APPLICATION', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Disclaimer: This is an official appointment booking portal for Aadhaar services. Please ensure all details are correct as per your documents.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: Color(0xFF666666), fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGovLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
      ),
    );
  }

  InputDecoration _buildGovInputDecoration(IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFF003366)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFFD1D5DB))),
      enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFFD1D5DB))),
      focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFF003366), width: 2)),
      filled: true,
      fillColor: Colors.white,
    );
  }
}
