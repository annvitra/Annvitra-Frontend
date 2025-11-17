import 'package:annvitra/delivery_partner_signup_screen.dart';
import 'package:annvitra/donor_signup_screen.dart';
import 'package:annvitra/farmers_page.dart';
import 'package:annvitra/ngo_signup_screen.dart';
import 'package:annvitra/user_role.dart';
import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  UserRole? _selectedRole;

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Invalid Input'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: const Text('Okay'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Choose your role",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 30),
                ...UserRole.values
                    .map((role) {
                      return UserRoleCard(
                        role: role,
                        isSelected: _selectedRole == role,
                        onTap: () {
                          setState(() {
                            _selectedRole = role;
                          });
                        },
                      );
                    })
                    .expand((widget) => [widget, const SizedBox(height: 16)]),
                MaterialButton(
                  height: 50,
                  onPressed: () {
                    if (_selectedRole == null) {
                      _showErrorDialog('Please choose a role to continue.');
                      return;
                    }
                    Widget nextPage;
                    switch (_selectedRole!) {
                      case UserRole.donor:
                        nextPage = const DonorSignUpScreen();
                        break;
                      case UserRole.ngo:
                        nextPage = const NgoSignUpScreen();
                        break;
                      case UserRole.deliveryPartner:
                        nextPage = const DeliveryPartnerSignUpScreen();
                        break;
                      case UserRole.farmers:
                        nextPage = const FarmersSignUpScreen();
                        break;
                    }
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => nextPage));
                  },
                  color: const Color(0xFF2E7D32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Text(
                    "Continue",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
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
}

class UserRoleCard extends StatelessWidget {
  final UserRole role;
  final bool isSelected;
  final VoidCallback onTap;

  const UserRoleCard({
    super.key,
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  String _getIconPathForRole(UserRole role) {
    switch (role) {
      case UserRole.donor:
        return 'assets/icons/healthy-heart.png';
      case UserRole.ngo:
        return 'assets/icons/building.png';
      case UserRole.deliveryPartner:
        return 'assets/icons/fast-delivery.png';
      case UserRole.farmers:
        return 'assets/icons/farmer.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: isSelected ? 8 : 2,
        color: isSelected ? const Color(0xFF2E7D32) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Image.asset(
                _getIconPathForRole(role),
                height: 40,
                width: 40,
                color: isSelected ? Colors.white : Colors.black54,
              ),
              const SizedBox(height: 10),
              Text(
                role.displayName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
