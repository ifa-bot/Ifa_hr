// lib/pages/signup_page_desktop.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/signinServices.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final Color primaryDark = const Color(0xFF251973);
  final Color secondaryDark = const Color(0xFF241C59);
  final Color accentGold = const Color(0xFFBFA584);
  final Color neutralBlack = const Color(0xFF0D0D0D);
  final Color backgroundColor = Colors.white;
  final Color surfaceColor = const Color(0xFFF5F4FA);
  final Color lightSurface = const Color(0xFFFAF9FF);
  final Color borderColor = const Color(0xFFE8E6F0);
  final Color textSecondary = const Color(0xFF5D5B7A);
  final Color successColor = const Color(0xFF27AE60);
  final Color errorColor = const Color(0xFFE74C3C);

  // Form controllers
  final TextEditingController _userCodeController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _contactNoController = TextEditingController();
  final TextEditingController _empIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _userDataFetched = false;
  bool _termsAccepted = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;
    final isDesktop = screenWidth >= 1200;

    return Scaffold(
      backgroundColor: surfaceColor,
      body: SafeArea(
        child: Container(
          height: screenHeight,
          child: Stack(
            children: [
              // Background decorative elements
              Positioned(
                top: -100,
                right: -150,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primaryDark.withOpacity(0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -120,
                left: -120,
                child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [accentGold.withOpacity(0.1), Colors.transparent],
                    ),
                  ),
                ),
              ),

              // Main content
              Center(
                child: Padding(
                  padding: EdgeInsets.all(isDesktop ? 40 : 24),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 1400 : (isTablet ? 900 : 600),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left side - Welcome & Info (visible on desktop/tablet)
                        if (isDesktop || isTablet)
                          Expanded(
                            flex: isDesktop ? 5 : 4,
                            child: _buildWelcomeSection(isDesktop, isTablet),
                          ),

                        SizedBox(width: (isDesktop || isTablet) ? 32 : 0),

                        // Right side - Signup Form
                        Expanded(
                          flex: isDesktop ? 4 : 5,
                          child: _buildSignupSection(isDesktop, isTablet),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(bool isDesktop, bool isTablet) {
    return Container(
      height: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 40 : 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryDark, secondaryDark],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Company Logo and Info
          Row(
            children: [
              Image.asset(
                'assets/YateemLogo.png',
                fit: BoxFit.cover,
                height: 70,
                width: 70,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: primaryDark,
                    child: const Icon(
                      Icons.business,
                      color: Colors.white,
                      size: 40,
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YATEEM AIR CONDITIONING WLL',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: isDesktop ? 18 : 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Employee Registration Portal',
                      style: GoogleFonts.poppins(
                        color: accentGold.withOpacity(0.9),
                        fontSize: isDesktop ? 14 : 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          // Welcome Text
          Text(
            'Join Our Team',
            style: GoogleFonts.lato(
              color: Colors.white,
              fontSize: isDesktop ? 56 : 42,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          Text(
            'Create Your Account',
            style: GoogleFonts.poppins(
              color: accentGold,
              fontSize: isDesktop ? 56 : 42,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 30),

          // Features/Benefits list
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _buildFeatureItem(
                  Icons.person_add_alt_1_outlined,
                  'Easy Registration',
                  'Quick and secure signup process',
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  Icons.dashboard_customize,
                  'Employee Dashboard',
                  'Access your work schedules and tasks',
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  Icons.security,
                  'Secure Access',
                  'Enterprise-grade security for your data',
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  Icons.support_agent,
                  '24/7 Support',
                  'Dedicated support team always available',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Additional Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: accentGold.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: accentGold, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Already have an account? Click the sign in link',
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupSection(bool isDesktop, bool isTablet) {
    return Container(
      height: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 40 : 30),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  _buildBackButton(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userDataFetched
                              ? 'Update Account'
                              : 'Create Account',
                          style: GoogleFonts.inter(
                            color: primaryDark,
                            fontSize: isDesktop ? 28 : 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _userDataFetched
                              ? 'Update your account information'
                              : 'Fill in your details to get started',
                          style: GoogleFonts.inter(
                            color: textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // User Code Field
              _buildFormField(
                label: 'User Code *',
                controller: _userCodeController,
                hintText: 'Enter your unique user code',
                icon: Icons.qr_code,
                onFieldSubmitted: (_) => _fetchUserDataOnEnter(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'User code is required';
                  }
                  if (value.length < 3) {
                    return 'User code must be at least 3 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Name Fields Row
              if (isDesktop || isTablet)
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        label: 'First Name *',
                        controller: _firstnameController,
                        hintText: 'Enter first name',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'First name is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildFormField(
                        label: 'Last Name *',
                        controller: _lastnameController,
                        hintText: 'Enter last name',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Last name is required';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildFormField(
                      label: 'First Name *',
                      controller: _firstnameController,
                      hintText: 'Enter first name',
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'First name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: 'Last Name *',
                      controller: _lastnameController,
                      hintText: 'Enter last name',
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Last name is required';
                        }
                        return null;
                      },
                    ),
                  ],
                ),

              const SizedBox(height: 16),

              // Email Field
              _buildFormField(
                label: 'Email Address *',
                controller: _emailController,
                hintText: 'Enter your email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Email is required';
                  }
                  if (!_isValidEmail(value)) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Contact No and EMP ID Row
              if (isDesktop || isTablet)
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        label: 'Contact No *',
                        controller: _contactNoController,
                        hintText: 'Enter contact number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Contact number is required';
                          }
                          if (value.length < 10) {
                            return 'Enter valid contact number';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildFormField(
                        label: 'EMP ID *',
                        controller: _empIdController,
                        hintText: 'Enter employee ID',
                        icon: Icons.badge_outlined,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'EMP ID is required';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildFormField(
                      label: 'Contact No *',
                      controller: _contactNoController,
                      hintText: 'Enter contact number',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Contact number is required';
                        }
                        if (value.length < 10) {
                          return 'Enter valid contact number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: 'EMP ID *',
                      controller: _empIdController,
                      hintText: 'Enter employee ID',
                      icon: Icons.badge_outlined,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'EMP ID is required';
                        }
                        return null;
                      },
                    ),
                  ],
                ),

              const SizedBox(height: 16),

              // Password Field
              _buildFormField(
                label: _userDataFetched ? 'New Password' : 'Password *',
                controller: _passwordController,
                hintText: _userDataFetched
                    ? 'Enter new password (leave empty to keep current)'
                    : 'Create a strong password',
                icon: Icons.lock_outline,
                obscureText: !_showPassword,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: textSecondary,
                  ),
                ),
                validator: (value) {
                  if (!_userDataFetched) {
                    if (value == null || value.isEmpty) {
                      return 'Password is required';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Confirm Password Field
              _buildFormField(
                label: _userDataFetched
                    ? 'Confirm New Password'
                    : 'Confirm Password *',
                controller: _confirmPasswordController,
                hintText: _userDataFetched
                    ? 'Confirm new password'
                    : 'Confirm your password',
                icon: Icons.lock_outline,
                obscureText: !_showConfirmPassword,
                suffixIcon: IconButton(
                  onPressed: () => setState(
                    () => _showConfirmPassword = !_showConfirmPassword,
                  ),
                  icon: Icon(
                    _showConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    size: 20,
                    color: textSecondary,
                  ),
                ),
                validator: (value) {
                  if (!_userDataFetched) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                  } else {
                    if (_passwordController.text.isNotEmpty) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Terms Checkbox
              Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _termsAccepted,
                      onChanged: (value) =>
                          setState(() => _termsAccepted = value ?? false),
                      activeColor: primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'I agree to the Terms and Conditions and Privacy Policy',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      text: 'Sign Up',
                      onPressed: _userDataFetched
                          ? null
                          : _validateAndInsertUser,
                      backgroundColor: primaryDark,
                      isLoading: _isLoading && !_userDataFetched,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionButton(
                      text: 'Update',
                      onPressed: _userDataFetched
                          ? _validateAndUpdateUser
                          : null,
                      backgroundColor: successColor,
                      isLoading: _isLoading && _userDataFetched,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Login Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _userDataFetched
                        ? 'Want to create new account?'
                        : 'Already have an account?',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (_userDataFetched) {
                        _resetToInsertMode();
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      _userDataFetched ? 'Sign Up' : 'Sign In',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: secondaryDark,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: GoogleFonts.inter(color: neutralBlack, fontSize: 14),
          onFieldSubmitted: onFieldSubmitted,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.inter(
              color: textSecondary.withOpacity(0.5),
              fontSize: 13,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(icon, color: primaryDark, size: 18),
            ),
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryDark, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 2),
            ),
            filled: true,
            fillColor: surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            errorStyle: GoogleFonts.inter(fontSize: 11, color: errorColor),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String text,
    VoidCallback? onPressed,
    required Color backgroundColor,
    required bool isLoading,
  }) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                text,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () {
        if (_userDataFetched) {
          _resetToInsertMode();
        } else {
          Navigator.pop(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: const Icon(
          Icons.arrow_back_rounded,
          size: 18,
          color: Color(0xFF5D5B7A),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accentGold.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accentGold, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _isValidEmail(String email) {
    const pattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    final regex = RegExp(pattern);
    return regex.hasMatch(email);
  }

  void _fetchUserDataOnEnter() {
    if (_userCodeController.text.isNotEmpty) {
      fetchUserData();
    }
  }

  Future<void> fetchUserData() async {
    setState(() => _isLoading = true);

    try {
      final user = await SigninMyApi.fetchUser(_userCodeController.text);

      if (user != null) {
        setState(() {
          _firstnameController.text =
              user['FIRSTNAME'] ?? user['firstname'] ?? '';
          _lastnameController.text = user['LASTNAME'] ?? user['lastname'] ?? '';
          _contactNoController.text =
              user['CONTACTNO'] ?? user['contactno'] ?? '';
          _empIdController.text = user['EMPNO'] ?? user['empno'] ?? '';
          _emailController.text = user['EMAIL_ID'] ?? '';
          _passwordController.text = user['DECRYPTED_PASSWORD'] ?? '';
          _confirmPasswordController.text = user['DECRYPTED_PASSWORD'] ?? '';
          _userDataFetched = true;
        });

        _showSnackbar('User data loaded successfully!', successColor);
      } else {
        setState(() {
          _userDataFetched = false;
          _clearForm();
        });
        _showSnackbar(
          'User not found. You can create a new account.',
          errorColor,
        );
      }
    } catch (e) {
      print('Error in fetchUserData: $e');
      setState(() => _userDataFetched = false);
      _showSnackbar('Error: ${e.toString()}', errorColor);
    }

    setState(() => _isLoading = false);
  }

  void _clearForm() {
    _userCodeController.clear();
    _firstnameController.clear();
    _lastnameController.clear();
    _emailController.clear();
    _contactNoController.clear();
    _empIdController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
    _termsAccepted = false;
  }

  void _resetToInsertMode() {
    setState(() {
      _userDataFetched = false;
      _clearForm();
    });
  }

  Future<void> _validateAndInsertUser() async {
    if (!_termsAccepted) {
      _showSnackbar(
        'Please accept the terms and conditions to continue',
        errorColor,
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final bool success = await SigninMyApi.postadUser(
        usercode: _userCodeController.text.toUpperCase(),
        password: _passwordController.text,
        firstname: _firstnameController.text.toUpperCase(),
        lastname: _lastnameController.text.toUpperCase(),
        contactno: _contactNoController.text,
        empno: _empIdController.text,
        emailId: _emailController.text,
      );

      setState(() => _isLoading = false);

      if (success) {
        _showSnackbar('Account created successfully!', successColor);
        _resetToInsertMode();
      } else {
        _showSnackbar('Registration failed. Please try again.', errorColor);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar('Registration failed: ${e.toString()}', errorColor);
    }
  }

  Future<void> _validateAndUpdateUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_passwordController.text.isNotEmpty) {
      if (_passwordController.text != _confirmPasswordController.text) {
        _showSnackbar('Passwords do not match', errorColor);
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final bool success = await SigninMyApi.updateAdUser(
        usercode: _userCodeController.text.toUpperCase(),
        password: _passwordController.text.isNotEmpty
            ? _passwordController.text
            : '',
        firstname: _firstnameController.text.toUpperCase(),
        lastname: _lastnameController.text.toUpperCase(),
        contactno: _contactNoController.text,
        empno: _empIdController.text,
        emailId: _emailController.text,
      );

      setState(() => _isLoading = false);

      if (success) {
        _showSnackbar('Account updated successfully!', successColor);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _resetToInsertMode();
          }
        });
      } else {
        _showSnackbar('Update failed. Please try again.', errorColor);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar('Update failed: ${e.toString()}', errorColor);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void dispose() {
    _userCodeController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _contactNoController.dispose();
    _empIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
