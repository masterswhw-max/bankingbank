import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../utils/responsive_utils.dart';
import 'main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _memberFound = false;
  Map<String, dynamic>? _memberData;

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final trimmedValue = value.trim();
    
    // FR 17: Valid email addresses containing "@" symbol
    if (!trimmedValue.contains('@')) {
      return 'Email must contain @ symbol';
    }
    
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(trimmedValue)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    final trimmedValue = value.trim();
    
    if (!RegExp(r'^\+1 \(\d{3}\) \d{3}-\d{4}$').hasMatch(trimmedValue)) {
      return 'Phone format: +1 (555) 123-4567';
    }
    
    return null;
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    
    final trimmedValue = value.trim();
    
    // FR 15: Username must be 6-20 alphanumeric characters
    if (trimmedValue.length < 6 || trimmedValue.length > 20) {
      return 'Username must be 6-20 characters long';
    }
    
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(trimmedValue)) {
      return 'Username must contain only alphanumeric characters';
    }
    
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    // FR 16: Password must have at least 8 characters with uppercase, lowercase, and digit
    if (value.length < 8) {
      return 'Password must be at least 8 characters long';
    }
    
    if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    
    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    
    if (!RegExp(r'(?=.*\d)').hasMatch(value)) {
      return 'Password must contain at least one digit';
    }
    
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  void _verifyMember() async {
    if (_emailController.text.isNotEmpty && _phoneController.text.isNotEmpty) {
      final member = await DatabaseService.validateExistingMember(
        _emailController.text,
        _phoneController.text,
      );
      
      setState(() {
        _memberFound = member != null;
        _memberData = member;
      });

      if (_memberFound) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member found: ${member!['name']}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No matching member found. Please check your details.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _register() async {
    if (_formKey.currentState!.validate() && _memberFound) {
      final success = await DatabaseService.registerExistingMember(
        _usernameController.text,
        _passwordController.text,
        _emailController.text,
        _phoneController.text,
      );

      if (success) {
        final user = await DatabaseService.getCurrentUser();
        if (user != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MainScreen(user: user)),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration failed. Username may already exist.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E3A8A),
              Color(0xFF3730A3),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: ResponsiveUtils.safeHeight(100),
                maxWidth: ResponsiveUtils.getMaxContentWidth(),
              ),
              child: Padding(
                padding: ResponsiveUtils.getSafePadding(),
                child: Column(
                  children: [
                    // Header
                    Container(
                      padding: ResponsiveUtils.getCardPadding(),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Colors.white, Color(0xFF3B82F6)]),
                        borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(24)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: ResponsiveUtils.adaptiveSpacing(20),
                            spreadRadius: ResponsiveUtils.adaptiveSpacing(2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.person_add,
                        size: ResponsiveUtils.getIconSize(48),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.adaptiveSpacing(32)),
                    
                    Text(
                      'Register as Member',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize(32),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.adaptiveSpacing(8)),
                    Text(
                      'Already a bank member? Register for online access',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize(16),
                        color: const Color(0xFFBFDBFE),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: ResponsiveUtils.adaptiveSpacing(48)),
                    
                    // Registration form
                    Container(
                      padding: ResponsiveUtils.getCardPadding(),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                        borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(16)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: ResponsiveUtils.adaptiveSpacing(20),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Step 1: Verify Membership',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: ResponsiveUtils.fontSize(18),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                            
                            // Email field
                            TextFormField(
                              controller: _emailController,
                              validator: _validateEmail,
                              style: TextStyle(color: Colors.white, fontSize: ResponsiveUtils.fontSize(16)),
                              decoration: InputDecoration(
                                labelText: 'Email Address',
                                labelStyle: TextStyle(color: Colors.white70, fontSize: ResponsiveUtils.fontSize(14)),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                ),
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                            
                            // Phone field
                            TextFormField(
                              controller: _phoneController,
                              validator: _validatePhone,
                              style: TextStyle(color: Colors.white, fontSize: ResponsiveUtils.fontSize(16)),
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                hintText: '+1 (555) 123-4567',
                                hintStyle: TextStyle(color: Colors.white38, fontSize: ResponsiveUtils.fontSize(14)),
                                labelStyle: TextStyle(color: Colors.white70, fontSize: ResponsiveUtils.fontSize(14)),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                ),
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                            
                            // Verify button
                            SizedBox(
                              width: double.infinity,
                              height: ResponsiveUtils.getButtonHeight(),
                              child: ElevatedButton(
                                onPressed: _verifyMember,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                  ),
                                ),
                                child: Text(
                                  'Verify Membership',
                                  style: TextStyle(
                                    fontSize: ResponsiveUtils.fontSize(16),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            
                            if (_memberFound) ...[
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(32)),
                              Text(
                                'Step 2: Create Login Credentials',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ResponsiveUtils.fontSize(18),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                              
                              // Username field
                              TextFormField(
                                controller: _usernameController,
                                validator: _validateUsername,
                                style: TextStyle(color: Colors.white, fontSize: ResponsiveUtils.fontSize(16)),
                                decoration: InputDecoration(
                                  labelText: 'Username',
                                  labelStyle: TextStyle(color: Colors.white70, fontSize: ResponsiveUtils.fontSize(14)),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.1),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                              
                              // Password field
                              TextFormField(
                                controller: _passwordController,
                                validator: _validatePassword,
                                obscureText: !_isPasswordVisible,
                                style: TextStyle(color: Colors.white, fontSize: ResponsiveUtils.fontSize(16)),
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  labelStyle: TextStyle(color: Colors.white70, fontSize: ResponsiveUtils.fontSize(14)),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.1),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                      color: Colors.white70,
                                      size: ResponsiveUtils.getIconSize(20),
                                    ),
                                    onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                              
                              // Confirm password field
                              TextFormField(
                                controller: _confirmPasswordController,
                                validator: _validateConfirmPassword,
                                obscureText: !_isConfirmPasswordVisible,
                                style: TextStyle(color: Colors.white, fontSize: ResponsiveUtils.fontSize(16)),
                                decoration: InputDecoration(
                                  labelText: 'Confirm Password',
                                  labelStyle: TextStyle(color: Colors.white70, fontSize: ResponsiveUtils.fontSize(14)),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.1),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                      color: Colors.white70,
                                      size: ResponsiveUtils.getIconSize(20),
                                    ),
                                    onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                                  ),
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(24)),
                              
                              // Register button
                              SizedBox(
                                width: double.infinity,
                                height: ResponsiveUtils.getButtonHeight(),
                                child: ElevatedButton(
                                  onPressed: _register,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF4338CA),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    ),
                                  ),
                                  child: Text(
                                    'Complete Registration',
                                    style: TextStyle(
                                      fontSize: ResponsiveUtils.fontSize(16),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.adaptiveSpacing(32)),
                    
                    // Back to login
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Back to Login',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: ResponsiveUtils.fontSize(16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}