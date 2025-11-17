import 'dart:io';
import 'package:annvitra/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class DeliveryPartnerSignUpScreen extends StatefulWidget {
  const DeliveryPartnerSignUpScreen({super.key});

  @override
  State<DeliveryPartnerSignUpScreen> createState() =>
      _DeliveryPartnerSignUpScreenState();
}

class _DeliveryPartnerSignUpScreenState
    extends State<DeliveryPartnerSignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _vehicleRegController = TextEditingController();
  final _passwordController = TextEditingController();
  final _areaController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _panController = TextEditingController();

  String? _selectedVehicleType;
  String? _selectedGender;
  bool _isPasswordObscured = true;
  XFile? _selfieImageFile;
  late AnimationController _controller;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _vehicleRegController.dispose();
    _passwordController.dispose();
    _areaController.dispose();
    _aadhaarController.dispose();
    _panController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://myannvitra-production.up.railway.app/auth/signup'),
      );

      request.fields.addAll({
        'role': 'deliveryPartner',
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'mobileNumber': _mobileController.text,
        'otp': _otpController.text,
        'email': _emailController.text,
        'vehicleRegistration': _vehicleRegController.text,
        'password': _passwordController.text,
        'vehicleType': _selectedVehicleType ?? '',
        'areaOfOperation': _areaController.text,
        'gender': _selectedGender ?? '',
        'aadhaarNumber': _aadhaarController.text,
        'panNumber': _panController.text,
      });

      if (_selfieImageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'selfie',
            _selfieImageFile!.path,
          ),
        );
      }

      try {
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 200 || response.statusCode == 201) {
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const MainScreen()),
              (Route<dynamic> route) => false,
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Sign-up failed: ${response.body}')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('An error occurred: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _pickSelfie() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
    );
    if (photo != null) {
      setState(() => _selfieImageFile = photo);
    }
  }

  Widget _buildAnimatedFormField({
    required Widget child,
    required double interval,
  }) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(interval, 1.0, curve: Curves.easeOut),
        ),
      ),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: _controller,
                curve: Interval(interval, 1.0, curve: Curves.easeOut),
              ),
            ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery Partner Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAnimatedFormField(
                interval: 0.0,
                child: Text(
                  "Become a Delivery Partner",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 32),
              _buildAnimatedFormField(
                interval: 0.1,
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _firstNameController,
                        decoration: const InputDecoration(
                          labelText: 'First Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) => value!.isEmpty
                            ? 'Please enter your first name'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _lastNameController,
                        decoration: const InputDecoration(
                          labelText: 'Last Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value!.isEmpty
                            ? 'Please enter your last name'
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.2,
                child: TextFormField(
                  controller: _mobileController,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_outlined),
                    helperText: 'Primary contact detail and login credential.',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your mobile number';
                    }
                    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                      return 'Please enter a valid 10-digit mobile number';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.3,
                child: TextFormField(
                  controller: _otpController,
                  decoration: const InputDecoration(
                    labelText: 'OTP',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.password_outlined),
                    helperText: 'Enter the OTP sent to your mobile number.',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter the OTP' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.4,
                child: TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(value)) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.5,
                child: TextFormField(
                  controller: _vehicleRegController,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Registration Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.abc_outlined),
                  ),
                  validator: (value) => value!.isEmpty
                      ? 'Please enter your vehicle registration'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.55,
                child: TextFormField(
                  controller: _passwordController,
                  obscureText: _isPasswordObscured,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordObscured
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () => setState(
                        () => _isPasswordObscured = !_isPasswordObscured,
                      ),
                    ),
                  ),
                  validator: (value) => value!.length < 6
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.6,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedVehicleType,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Type',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.two_wheeler_outlined),
                    helperText:
                        'Helps classify availability and delivery capacity.',
                  ),
                  items: ['Petrol', 'EV', 'Rental']
                      .map(
                        (label) =>
                            DropdownMenuItem<String>(
                              value: label,
                              child: Text(label),
                            ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedVehicleType = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Please select a vehicle type' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.65,
                child: TextFormField(
                  controller: _areaController,
                  decoration: const InputDecoration(
                    labelText: 'Area of Operation',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.map_outlined),
                    helperText:
                        'Defines the delivery zones where you can work.',
                  ),
                  validator: (value) => value!.isEmpty
                      ? 'Please enter your area of operation'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.7,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Gender (Optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.wc_outlined),
                  ),
                  items: ['Male', 'Female', 'Other']
                      .map(
                        (label) =>
                            DropdownMenuItem(value: label, child: Text(label)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.75,
                child: TextFormField(
                  controller: _aadhaarController,
                  decoration: const InputDecoration(
                    labelText: 'Aadhaar Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge_outlined),
                    helperText: 'Required for identity verification.',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your Aadhaar number';
                    }
                    if (!RegExp(r'^[0-9]{12}$').hasMatch(value)) {
                      return 'Please enter a valid 12-digit Aadhaar number';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.8,
                child: TextFormField(
                  controller: _panController,
                  decoration: const InputDecoration(
                    labelText: 'PAN Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.credit_card_outlined),
                    helperText:
                        'Needed for payment processing and tax compliance.',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your PAN number';
                    }
                    if (!RegExp(
                      r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid PAN number (e.g., ABCDE1234F)';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.85,
                child: _selfieImageFile == null
                    ? OutlinedButton.icon(
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Upload Selfie'),
                        onPressed: _pickSelfie,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      )
                    : Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_selfieImageFile!.path),
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                          TextButton(
                            onPressed: _pickSelfie,
                            child: const Text('Retake Selfie'),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.9,
                child: const ListTile(
                  leading: Icon(Icons.location_on_outlined),
                  title: Text('Location Access'),
                  subtitle: Text('Used to assign the nearest delivery tasks.'),
                ),
              ),
              const SizedBox(height: 32),
              _buildAnimatedFormField(
                interval: 0.95,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signUp,
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        )
                      : const Text('Sign Up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
