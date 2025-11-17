import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class FarmersSignUpScreen extends StatefulWidget {
  const FarmersSignUpScreen({super.key});

  @override
  State<FarmersSignUpScreen> createState() => _FarmerSignUpScreenState();
}

class _FarmerSignUpScreenState extends State<FarmersSignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _farmNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _quantityController = TextEditingController();
  final _bankAccountController = TextEditingController();

  late AnimationController _controller;
  String? _selectedProduceType;
  XFile? _farmImageFile;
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
    _farmNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _quantityController.dispose();
    _bankAccountController.dispose();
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
        'role': 'farmer',
        'farmName': _farmNameController.text,
        'ownerName': _ownerNameController.text,
        'phoneNumber': _phoneController.text,
        'farmAddress': _addressController.text,
        'produceType': _selectedProduceType ?? '',
        'quantityRange': _quantityController.text,
        'bankAccountNumber': _bankAccountController.text,
      });

      if (_farmImageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'farmImage',
            _farmImageFile!.path,
          ),
        );
      }

      try {
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 200 || response.statusCode == 201) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Registration successful!')),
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

  Future<void> _pickFarmImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _farmImageFile = image;
      });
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
      appBar: AppBar(title: const Text('Farmer / Supplier Details')),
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
                  "Become a Supplier",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 32),
              _buildAnimatedFormField(
                interval: 0.1,
                child: TextFormField(
                  controller: _farmNameController,
                  decoration: const InputDecoration(
                    labelText: 'Farm Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business_outlined),
                    helperText: 'Registered name of the farm or business.',
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter the farm name' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.2,
                child: TextFormField(
                  controller: _ownerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Owner Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter the owner name' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.3,
                child: TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_outlined),
                    helperText: 'Used for communication and login.',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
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
                interval: 0.4,
                child: TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Farm Address',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  maxLines: 3,
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter the farm address' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.5,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedProduceType,
                  decoration: const InputDecoration(
                    labelText: 'Type of Produce',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.eco_outlined),
                  ),
                  items: ['Vegetables', 'Fruits', 'Dairy', 'Grains', 'Other']
                      .map(
                        (label) =>
                            DropdownMenuItem(value: label, child: Text(label)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedProduceType = value);
                  },
                  validator: (value) =>
                      value == null ? 'Please select a produce type' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.6,
                child: TextFormField(
                  controller: _quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Quantity Range (e.g., 50kg/week)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.production_quantity_limits),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? 'Please enter a typical quantity' : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.7,
                child: TextFormField(
                  controller: _bankAccountController,
                  decoration: const InputDecoration(
                    labelText: 'Bank Account Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty
                      ? 'Please enter your bank account number'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              _buildAnimatedFormField(
                interval: 0.8,
                child: _farmImageFile == null
                    ? OutlinedButton.icon(
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: const Text('Upload Farm Photo (Optional)'),
                        onPressed: _pickFarmImage,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      )
                    : Column(
                        children: [
                          Image.file(File(_farmImageFile!.path), height: 150),
                          TextButton(
                            onPressed: _pickFarmImage,
                            child: const Text('Change Photo'),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 32),
              _buildAnimatedFormField(
                interval: 0.9,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signUp,
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        )
                      : const Text('Register Farm'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
