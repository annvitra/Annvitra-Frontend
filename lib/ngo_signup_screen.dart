import 'dart:io';
import 'package:annvitra/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class NgoSignUpScreen extends StatefulWidget {
  const NgoSignUpScreen({super.key});

  @override
  State<NgoSignUpScreen> createState() => _NgoSignUpScreenState();
}

class _NgoSignUpScreenState extends State<NgoSignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _ngoNameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _pickupLocationsController = TextEditingController();
  final _operationAreaController = TextEditingController();
  final _purposeController = TextEditingController();
  final _bankDetailsController = TextEditingController();

  late AnimationController _controller;
  XFile? _idProofFile;
  XFile? _logoFile;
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
    _ngoNameController.dispose();
    _contactPersonController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _regNumberController.dispose();
    _addressController.dispose();
    _pickupLocationsController.dispose();
    _operationAreaController.dispose();
    _purposeController.dispose();
    _bankDetailsController.dispose();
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
        'role': 'ngo',
        'ngoName': _ngoNameController.text,
        'contactPerson': _contactPersonController.text,
        'phoneNumber': _phoneController.text,
        'otp': _otpController.text,
        'registrationNumber': _regNumberController.text,
        'address': _addressController.text,
        'pickupLocations': _pickupLocationsController.text,
        'areaOfOperation': _operationAreaController.text,
        'purpose': _purposeController.text,
        'bankDetails': _bankDetailsController.text,
      });

      if (_idProofFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('idProof', _idProofFile!.path),
        );
      }
      if (_logoFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('logo', _logoFile!.path),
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
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _pickIdProof() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _idProofFile = image;
      });
    }
  }

  Future<void> _pickLogo() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _logoFile = image);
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
      appBar: AppBar(title: const Text('NGO Details')),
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
                  "Register your Organization",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 32),
              _buildAnimatedFormField(
                interval: 0.1,
                child: TextFormField(
                  controller: _ngoNameController,
                  decoration: InputDecoration(
                    labelText: 'NGO Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.corporate_fare_outlined),
                    helperText: 'Official registered name of the organization.',
                  ),
                  validator: (value) => value!.isEmpty
                      ? 'Please enter the organization name'
                      : null,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Contact Information",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.2,
                child: TextFormField(
                  controller: _contactPersonController,
                  decoration: const InputDecoration(
                    labelText: 'Contact Person',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) => value!.isEmpty
                      ? 'Please enter the contact person\'s name'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.3,
                child: TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_outlined),
                    helperText: 'Used for login, updates, and verification.',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a phone number';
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
                interval: 0.35,
                child: TextFormField(
                  controller: _otpController,
                  decoration: InputDecoration(
                    labelText: 'OTP Verification',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.password_outlined),
                    helperText: 'Enter the OTP sent to your mobile number.',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter the OTP' : null,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Verification & Compliance",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.4,
                child: TextFormField(
                  controller: _regNumberController,
                  decoration: const InputDecoration(
                    labelText: 'NGO Registration Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.verified_outlined),
                  ),
                  validator: (value) => value!.isEmpty
                      ? 'Please enter your registration number'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.45,
                child: _idProofFile == null
                    ? OutlinedButton.icon(
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: const Text(
                          'Upload Aadhar / ID Proof (Optional)',
                        ),
                        onPressed: _pickIdProof,
                      )
                    : Column(
                        children: [
                          Image.file(File(_idProofFile!.path), height: 150),
                          TextButton(
                            onPressed: _pickIdProof,
                            child: const Text('Change ID Proof'),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              Text(
                "Location & Operations",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.5,
                child: TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Registered Address',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  maxLines: 3,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter the address' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.55,
                child: TextFormField(
                  controller: _pickupLocationsController,
                  decoration: const InputDecoration(
                    labelText: 'Pickup / Delivery Locations',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.add_location_alt_outlined),
                  ),
                  maxLines: 2,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.6,
                child: TextFormField(
                  controller: _operationAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Area of Operation',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.65,
                child: TextFormField(
                  controller: _purposeController,
                  decoration: const InputDecoration(
                    labelText: 'Purpose / Category',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category_outlined),
                    helperText:
                        'e.g., food distribution, orphanage, elderly care',
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter a purpose' : null,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Optional Information",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.7,
                child: TextFormField(
                  controller: _bankDetailsController,
                  decoration: const InputDecoration(
                    labelText: 'Bank Account Details (Optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.75,
                child: _logoFile == null
                    ? OutlinedButton.icon(
                        icon: const Icon(Icons.image_outlined),
                        label: const Text(
                          'Upload Logo / Organization Image (Optional)',
                        ),
                        onPressed: _pickLogo,
                      )
                    : Column(
                        children: [
                          Image.file(File(_logoFile!.path), height: 150),
                          TextButton(
                            onPressed: _pickLogo,
                            child: const Text('Change Logo'),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              _buildAnimatedFormField(
                interval: 0.8,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signUp,
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        )
                      : const Text('Register Organization'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
