import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../core/api_client.dart';
import '../services/solar_service.dart';
import 'booking_success_screen.dart';

class SolarInquiryFormScreen extends StatefulWidget {
  final Map<String, dynamic> brand;

  const SolarInquiryFormScreen({super.key, required this.brand});

  @override
  State<SolarInquiryFormScreen> createState() => _SolarInquiryFormScreenState();
}

class _SolarInquiryFormScreenState extends State<SolarInquiryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _kwController = TextEditingController();
  final _addressController = TextEditingController();

  bool _isAddressFormVisible = false;
  bool _isSubmitting = false;
  bool _isLocating = false;

  final _houseNoController = TextEditingController();
  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();

  final SolarService _solarService = SolarService(ApiClient());

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _kwController.dispose();
    _addressController.dispose();
    _houseNoController.dispose();
    _streetController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSubmitting = true);
      
      try {
        final payload = {
          "name": _nameController.text.trim(),
          "phone": _phoneController.text.trim(),
          "capacityKw": double.tryParse(_kwController.text) ?? 0.0,
          "brandName": widget.brand['name'],
          "address": {
            "houseNo": _houseNoController.text.trim(),
            "street": _streetController.text.trim(),
            "city": _cityController.text.trim(),
            "state": _stateController.text.trim(),
            "pincode": _pincodeController.text.trim(),
            "fullAddress": _addressController.text.trim(),
          }
        };

        final response = await _solarService.submitInquiry(payload);
        
        if (response != null && mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BookingSuccessScreen(
                planName: 'Solar Solution (${widget.brand['name']})',
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error submitting inquiry: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
    }
  }

  Future<bool?> _showLocationDisclosure() async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.location_on, color: Color(0xFF003366)),
            SizedBox(width: 8),
            Text('Location Access'),
          ],
        ),
        content: const Text(
          'BMG Mobile App collects location data to automatically identify your service area and fill your installation address. This ensures faster service delivery and accurate technician assignment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('NOT NOW', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF003366),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('CONTINUE'),
          ),
        ],
      ),
    );
  }

  Future<void> _locateMe() async {
    // STEP 1: Check current permission status
    LocationPermission permission = await Geolocator.checkPermission();

    // STEP 2: Show prominent disclosure + request permission if needed
    // (Google Play requires disclosure BEFORE the OS permission dialog)
    if (permission == LocationPermission.denied) {
      final confirmed = await _showLocationDisclosure();
      if (confirmed != true) {
        // User declined — open address form so they can type manually
        setState(() => _isAddressFormVisible = true);
        return;
      }
      permission = await Geolocator.requestPermission();
    }

    // STEP 3: Handle permanently denied
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Location permission permanently denied. Enable it in Settings to auto-fill your address.',
            ),
            backgroundColor: const Color(0xFF003366),
            action: SnackBarAction(
              label: 'SETTINGS',
              textColor: Colors.white,
              onPressed: () => Geolocator.openAppSettings(),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
        setState(() => _isAddressFormVisible = true);
      }
      return;
    }

    // STEP 4: Check if GPS is turned on
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('GPS is off. Turn on Location Services to auto-fill your address.'),
            backgroundColor: const Color(0xFF003366),
            action: SnackBarAction(
              label: 'SETTINGS',
              textColor: Colors.white,
              onPressed: () => Geolocator.openLocationSettings(),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
        setState(() => _isAddressFormVisible = true);
      }
      return;
    }

    // STEP 5: All good — fetch location
    setState(() => _isLocating = true);
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _houseNoController.text = place.subThoroughfare ?? '';
          _streetController.text = place.thoroughfare ?? place.name ?? '';
          _cityController.text = place.locality ?? '';
          _stateController.text = place.administrativeArea ?? '';
          _pincodeController.text = place.postalCode ?? '';

          final addressParts = [
            if (place.name != null && place.name!.isNotEmpty) place.name,
            if (place.street != null && place.street!.isNotEmpty) place.street,
            if (place.locality != null && place.locality!.isNotEmpty) place.locality,
            if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) place.administrativeArea,
            if (place.postalCode != null && place.postalCode!.isNotEmpty) place.postalCode,
          ];
          _addressController.text = addressParts.join(', ');
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Location updated successfully!'),
              backgroundColor: Color(0xFF128807),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not get location. Please enter address manually.'),
            backgroundColor: Color(0xFF003366),
          ),
        );
        setState(() => _isAddressFormVisible = true);
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F8),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Government Style Header Space
              SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.top + 70)),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Official Document Container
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
                                'SOLAR INSTALLATION APPLICATION',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF003366),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Partner Brand: ${widget.brand['name']}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 24),
                              
                              _buildGovLabel('Applicant Full Name'),
                              TextFormField(
                                controller: _nameController,
                                decoration: _buildGovInputDecoration(Icons.person),
                                validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                              ),
                              const SizedBox(height: 16),
                              
                              _buildGovLabel('Contact Mobile Number'),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: _buildGovInputDecoration(Icons.phone_android),
                                validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                              ),
                              const SizedBox(height: 16),
                              
                              _buildGovLabel('Required System Capacity (KW)'),
                              TextFormField(
                                controller: _kwController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: _buildGovInputDecoration(Icons.bolt),
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'Required';
                                  if (double.tryParse(value) == null) return 'Invalid number';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              
                              if (!_isAddressFormVisible) ...[
                                _buildGovLabel('Installation Site Address'),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _addressController,
                                        readOnly: true,
                                        onTap: () => setState(() => _isAddressFormVisible = true),
                                        maxLines: 2,
                                        decoration: _buildGovInputDecoration(Icons.location_on),
                                        validator: (value) => !_isAddressFormVisible && (value == null || value.isEmpty) ? 'Required' : null,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: _isLocating ? null : _locateMe,
                                      icon: _isLocating 
                                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF003366)))
                                        : const Icon(Icons.my_location, color: Color(0xFF003366)),
                                      style: IconButton.styleFrom(
                                        backgroundColor: const Color(0xFFF2F5F8),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                _buildAddressForm(),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: _isSubmitting ? null : _submitForm,
                            icon: _isSubmitting ? const SizedBox.shrink() : const Icon(Icons.check_circle_outline),
                            label: _isSubmitting 
                                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                : const Text('SUBMIT APPLICATION', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF003366),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // Official Portal Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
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
                    bottom: false,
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
                            'National Solar Portal',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF003366),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFF9933), size: 28),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGovLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF374151), letterSpacing: 0.5),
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

  Widget _buildAddressForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFD1D5DB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('SITE DETAILS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF003366))),
              IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => setState(() => _isAddressFormVisible = false)),
            ],
          ),
          const SizedBox(height: 12),
          _buildAddressField(_houseNoController, 'PLOT / HOUSE NO'),
          const SizedBox(height: 12),
          _buildAddressField(_streetController, 'STREET / LOCALITY'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAddressField(_cityController, 'CITY')),
              const SizedBox(width: 12),
              Expanded(child: _buildAddressField(_pincodeController, 'PINCODE', type: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 12),
          _buildAddressField(_stateController, 'STATE'),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final addressParts = [
                  if (_houseNoController.text.isNotEmpty) _houseNoController.text.trim(),
                  if (_streetController.text.isNotEmpty) _streetController.text.trim(),
                  if (_cityController.text.isNotEmpty) _cityController.text.trim(),
                  if (_stateController.text.isNotEmpty) _stateController.text.trim(),
                  if (_pincodeController.text.isNotEmpty) _pincodeController.text.trim(),
                ];
                setState(() {
                  _addressController.text = addressParts.join(', ');
                  _isAddressFormVisible = false;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF003366),
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
              ),
              child: const Text('SAVE SITE ADDRESS'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressField(TextEditingController controller, String label, {TextInputType type = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Color(0xFFD1D5DB))),
      ),
      validator: (value) => _isAddressFormVisible && (value == null || value.trim().isEmpty) ? 'Required' : null,
    );
  }
}
