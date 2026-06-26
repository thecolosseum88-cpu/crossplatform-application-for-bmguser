import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import '../models/lead_model.dart';
import '../services/auth_service.dart';
import '../services/lead_service.dart';
import '../core/api_client.dart';
import 'booking_success_screen.dart';

class FttxPlanFormScreen extends StatefulWidget {
  final Map<String, dynamic> plan;

  const FttxPlanFormScreen({super.key, required this.plan});

  @override
  State<FttxPlanFormScreen> createState() => _FttxPlanFormScreenState();
}

class _FttxPlanFormScreenState extends State<FttxPlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  final LeadService _leadService = LeadService(ApiClient());
  final AuthService _authService = AuthService(ApiClient());

  bool _isLoading = false;
  bool _otpSent = false;
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  bool _isAddressFormVisible = false;

  final _houseNoController = TextEditingController();
  final _streetController = TextEditingController();
  final _localityController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _houseNoController.dispose();
    _streetController.dispose();
    _localityController.dispose();
    _landmarkController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number first.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final otpId = await _authService.sendOtp(phone);
      setState(() {
        _otpSent = true;
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent to your phone number.')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending OTP: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      if (!_otpSent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please send and verify OTP first.')),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        // Step 1: Verify OTP
        final isVerified = await _authService.verifyOtp(
          _phoneController.text.trim(),
          _otpController.text.trim(),
        );

        if (!isVerified) {
          throw Exception('Invalid OTP. Please try again.');
        }

        // Step 2: Create Lead
        final lead = LeadModel(
          id: '', // Backend generates ID
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          planId: widget.plan['id'], // Use id from the plan map
          address: AddressModel(
            apartment: _houseNoController.text.trim(),
            street: _streetController.text.trim(),
            locality: _localityController.text.trim(),
            landmark: _landmarkController.text.trim(),
            city: _cityController.text.trim(),
            state: _stateController.text.trim(),
            pincode: _pincodeController.text.trim(),
          ),
          status: 'NEW',
          latitude: double.tryParse(_latController.text.trim()),
          longitude: double.tryParse(_lngController.text.trim()),
        );

        await _leadService.createLead(lead);

        setState(() => _isLoading = false);
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BookingSuccessScreen(
                planName: widget.plan['name'],
              ),
            ),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        String errorMessage = e.toString();

        if (e is DioException && e.response != null && e.response?.data != null) {
          final data = e.response?.data;
          if (data is Map && data.containsKey('message')) {
            errorMessage = data['message'];
          } else if (data is String) {
            errorMessage = data;
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $errorMessage'),
              backgroundColor: Colors.red,
            ),
          );
        }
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
            Icon(Icons.location_on, color: Color(0xFF0055A4)),
            SizedBox(width: 8),
            Text('Location Access'),
          ],
        ),
        content: const Text(
          'BMG Mobile App collects location data to automatically identifying your installation area and help fill your address. This ensures faster service setup and accurate technician routing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('NOT NOW', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0055A4),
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
        // User declined disclosure — open address form so they can type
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
            backgroundColor: const Color(0xFF0055A4),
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
            backgroundColor: const Color(0xFF0055A4),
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
    setState(() => _isLoading = true);
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _latController.text = position.latitude.toStringAsFixed(6);
        _lngController.text = position.longitude.toStringAsFixed(6);
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Location fetched successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not get location. Please enter address manually.'),
            backgroundColor: Color(0xFF0055A4),
          ),
        );
        setState(() => _isAddressFormVisible = true);
      }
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
          

          // Main Form Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Floating Form Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Enter Details',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please provide your information to schedule installation.',
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 24),
                          
                          _buildLabel('Full Name'),
                          TextFormField(
                            controller: _nameController,
                            decoration: _buildInputDecoration(Icons.person_outline, 'e.g. John Doe'),
                            validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null,
                          ),
                          const SizedBox(height: 20),
                          
                          _buildLabel('Phone Number'),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _buildInputDecoration(Icons.phone_outlined, 'e.g. 9988776655'),
                            validator: (value) => value == null || value.isEmpty ? 'Please enter your phone number' : null,
                          ),
                          const SizedBox(height: 20),
                          
                          if (_otpSent) ...[
                            _buildLabel('Enter OTP'),
                            TextFormField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              decoration: _buildInputDecoration(Icons.lock_outline, '6-digit code'),
                              validator: (value) => value == null || value.isEmpty ? 'Please enter OTP' : null,
                            ),
                            const SizedBox(height: 20),
                          ] else ...[
                            _buildGradientButton(
                              onTap: _isLoading ? null : _sendOtp,
                              text: 'Send OTP',
                              icon: Icons.send_rounded,
                              isLoading: _isLoading,
                              colors: [const Color(0xFF43938E), const Color(0xFF2D6A65)],
                            ),
                            const SizedBox(height: 20),
                          ],
                          
                          _buildLabel('Email Address'),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _buildInputDecoration(Icons.email_outlined, 'e.g. john@example.com'),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Please enter your email';
                              if (!value.contains('@')) return 'Please enter a valid email';
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          
                          // Geolocation Section
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0055A4).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, color: Color(0xFF0055A4), size: 20),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Geolocation',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0055A4)),
                                    ),
                                    const Spacer(),
                                    if (_isLoading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(child: _buildLocationField(_latController, 'Latitude')),
                                    const SizedBox(width: 8),
                                    Expanded(child: _buildLocationField(_lngController, 'Longitude')),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextButton.icon(
                                  onPressed: _isLoading ? null : _locateMe,
                                  icon: const Icon(Icons.my_location, size: 18),
                                  label: const Text('Auto Fetch Location'),
                                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF0055A4)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          if (!_isAddressFormVisible) ...[
                            _buildLabel('Installation Address'),
                            TextFormField(
                              controller: _addressController,
                              readOnly: true,
                              onTap: () => setState(() => _isAddressFormVisible = true),
                              maxLines: 2,
                              decoration: _buildInputDecoration(Icons.home_outlined, 'Tap to enter address'),
                              validator: (value) => !_isAddressFormVisible && (value == null || value.isEmpty) ? 'Required' : null,
                            ),
                          ] else ...[
                            _buildAddressForm(),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Final Submit Button
                    _buildGradientButton(
                      onTap: _isLoading ? null : _submitForm,
                      text: 'Confirm Booking',
                      icon: Icons.check_circle_outline,
                      isLoading: _isLoading,
                      colors: [const Color(0xFF0055A4), const Color(0xFF0077CC)],
                      height: 60,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          // Custom Gradient Header (Placed at the end of Stack for interactivity)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10, bottom: 20),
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
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Book ${widget.plan['name']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for back button
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(IconData icon, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFF0055A4), size: 20),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0055A4), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  Widget _buildLocationField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade200)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
    );
  }

  Widget _buildGradientButton({
    required VoidCallback? onTap,
    required String text,
    required IconData icon,
    bool isLoading = false,
    required List<Color> colors,
    double height = 50,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: colors.last.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      text,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildAddressForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Enter Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _isAddressFormVisible = false)),
            ],
          ),
          const SizedBox(height: 12),
          _buildAddressField(_houseNoController, 'Apartment/House No.'),
          const SizedBox(height: 12),
          _buildAddressField(_streetController, 'Street'),
          const SizedBox(height: 12),
          _buildAddressField(_localityController, 'Locality/Area'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAddressField(_cityController, 'City')),
              const SizedBox(width: 12),
              Expanded(child: _buildAddressField(_pincodeController, 'Pincode', type: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 12),
          _buildAddressField(_stateController, 'State'),
          const SizedBox(height: 16),
          _buildGradientButton(
            onTap: () {
              if (_formKey.currentState!.validate()) {
                final addressParts = [
                  if (_houseNoController.text.isNotEmpty) _houseNoController.text.trim(),
                  if (_streetController.text.isNotEmpty) _streetController.text.trim(),
                  if (_localityController.text.isNotEmpty) _localityController.text.trim(),
                  if (_landmarkController.text.isNotEmpty) 'Lmk: ${_landmarkController.text.trim()}',
                  if (_cityController.text.isNotEmpty) _cityController.text.trim(),
                  if (_stateController.text.isNotEmpty) _stateController.text.trim(),
                  if (_pincodeController.text.isNotEmpty) _pincodeController.text.trim(),
                ];
                setState(() {
                  _addressController.text = addressParts.join(', ');
                  _isAddressFormVisible = false;
                });
              }
            },
            text: 'Save Address',
            icon: Icons.save_outlined,
            colors: [const Color(0xFF0055A4), const Color(0xFF0077CC)],
          ),
        ],
      ),
    );
  }

  Widget _buildAddressField(TextEditingController controller, String label, {TextInputType type = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade200)),
      ),
      validator: (value) => _isAddressFormVisible && (value == null || value.trim().isEmpty) ? 'Required' : null,
    );
  }
}
