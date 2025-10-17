import 'package:flutter/material.dart';
import 'main_screen.dart';
import 'register_screen.dart';
import '../services/database_service.dart';
import '../services/transaction_manager.dart';
import '../utils/responsive_utils.dart';
import '../models/user.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _useBiometric = false;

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

  void _login() async {
    if (_formKey.currentState!.validate()) {
      if (_useBiometric) {
        _showBiometricNotImplemented();
        return;
      }

      try {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );

        // Authenticate user
        final user = await DatabaseService.authenticateUser(
          _usernameController.text.trim(),
          _passwordController.text,
        );
        
        // Hide loading indicator
        if (mounted) Navigator.pop(context);
        
        if (user != null) {
          // Initialize transaction manager with user
          await TransactionManager.setCurrentUser(user);
          
          // Navigate to main screen
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MainScreen(user: user)),
            );
          }
        } else {
          _showErrorMessage('Invalid username or password. Please try again.');
        }
      } catch (e) {
        // Hide loading indicator
        if (mounted) Navigator.pop(context);
        _showErrorMessage('Login failed. Please check your connection and try again.');
      }
    }
  }

  void _showBiometricNotImplemented() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Biometric authentication is not yet implemented'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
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
              Color(0xFF0F172A), // slate-900
              Color(0xFF1E3A8A), // blue-900
              Color(0xFF3730A3), // indigo-900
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
                  mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Header with shield icon
                Container(
                  padding: EdgeInsets.all(ResponsiveUtils.spacing(24)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white, Color(0xFF3B82F6)],
                    ),
                    borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(24)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: ResponsiveUtils.spacing(20),
                        spreadRadius: ResponsiveUtils.spacing(2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.security,
                    size: ResponsiveUtils.getIconSize(48),
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.spacing(32)),
                
                // Title and subtitle
                Text(
                  'EZ Bank',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize(36),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.spacing(8)),
                Text(
                  'The Bank You Trust',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize(18),
                    color: const Color(0xFFBFDBFE), // blue-200
                  ),
                ),
                SizedBox(height: ResponsiveUtils.spacing(48)),
                
                // Login card with glassmorphism
                Container(
                  padding: EdgeInsets.all(ResponsiveUtils.spacing(24)),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(16)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: ResponsiveUtils.spacing(20),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Auth method toggle
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _useBiometric = false),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.spacing(12)),
                                  decoration: BoxDecoration(
                                    color: !_useBiometric 
                                        ? Colors.white.withOpacity(0.2)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(8)),
                                  ),
                                  child: Text(
                                    'Password',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: ResponsiveUtils.fontSize(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: ResponsiveUtils.spacing(8)),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _useBiometric = true),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.spacing(12)),
                                  decoration: BoxDecoration(
                                    color: _useBiometric 
                                        ? Colors.white.withOpacity(0.2)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(8)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.fingerprint, color: Colors.white, size: ResponsiveUtils.getIconSize(16)),
                                      SizedBox(width: ResponsiveUtils.spacing(4)),
                                      Text(
                                        'Biometric',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: ResponsiveUtils.fontSize(14),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ResponsiveUtils.spacing(24)),
                        
                        if (!_useBiometric) ...[
                          // Username field
                          TextFormField(
                            controller: _usernameController,
                            validator: _validateUsername,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: ResponsiveUtils.fontSize(16),
                            ),
                            decoration: InputDecoration(
                              labelText: 'Username',
                              labelStyle: TextStyle(
                                color: Colors.white70,
                                fontSize: ResponsiveUtils.fontSize(14),
                              ),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.1),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(8)),
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(8)),
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: ResponsiveUtils.spacing(16)),
                          
                          // Password field
                          TextFormField(
                            controller: _passwordController,
                            validator: _validatePassword,
                            obscureText: !_isPasswordVisible,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: ResponsiveUtils.fontSize(16),
                            ),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle: TextStyle(
                                color: Colors.white70,
                                fontSize: ResponsiveUtils.fontSize(14),
                              ),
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
                                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(8)),
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(8)),
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          // Biometric login
                          SizedBox(
                            height: ResponsiveUtils.getContainerHeight(120),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.fingerprint,
                                  size: ResponsiveUtils.getIconSize(48),
                                  color: Colors.white.withOpacity(0.8),
                                ),
                                SizedBox(height: ResponsiveUtils.spacing(16)),
                                Text(
                                  'Touch sensor to login',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: ResponsiveUtils.fontSize(16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        
                        SizedBox(height: ResponsiveUtils.spacing(24)),
                        
                        // Login button
                        SizedBox(
                          width: double.infinity,
                          height: ResponsiveUtils.getContainerHeight(48),
                          child: ElevatedButton(
                            onPressed: _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF4338CA), // indigo-700
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(8)),
                              ),
                            ),
                            child: Text(
                              'Login',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.fontSize(16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                SizedBox(height: ResponsiveUtils.spacing(32)),
                
                // Footer
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock,
                          size: ResponsiveUtils.getIconSize(16),
                          color: Colors.white.withOpacity(0.7),
                        ),
                        SizedBox(width: ResponsiveUtils.spacing(8)),
                        Text(
                          'SSL Encrypted',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: ResponsiveUtils.fontSize(14),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: ResponsiveUtils.spacing(8)),
                    Text(
                      'Need help? Contact support',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: ResponsiveUtils.fontSize(14),
                      ),
                    ),
                    SizedBox(height: ResponsiveUtils.spacing(16)),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      ),
                      child: Text(
                        'Register as Existing Member',
                        style: TextStyle(
                          color: Colors.white, 
                          fontSize: ResponsiveUtils.fontSize(16), 
                          fontWeight: FontWeight.w600
                        ),
                      ),
                    ),
                  ],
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