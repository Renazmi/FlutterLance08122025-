import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dashboard_screen.dart';
// Keep Firebase imports but comment them out - DISCONNECTED FROM FIREBASE
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _errorMessage;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Security questions list
  final List<String> _securityQuestions = [
    'What is your mother\'s maiden name?',
    'What was the name of your first pet?',
    'In which city were you born?',
    'What was your childhood nickname?',
    'What is the name of the street you grew up on?',
    'What was the make of your first car?',
    'What is your favorite book?',
    'What is the name of your favorite teacher?',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });
    
    try {
      String input = _usernameController.text.trim();
      String password = _passwordController.text; //DISCONNECTED FROM FIREBASE
      
      // Allow login with empty fields for testing
      if (input.isEmpty && password.isEmpty) {
        // Skip Firebase auth and go directly to dashboard
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => DashboardScreen(username: "TestUser", email: "test@example.com")),
        );
        return;
      }
      
      // Static account: Lance / Lance
      if (input.toLowerCase() == 'lance' && password == 'Lance') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => DashboardScreen(username: "Lance", email: "lance@example.com")),
        );
        return;
      }
      
      // If fields are not empty, proceed with normal authentication
      if (input.isEmpty) {
        setState(() {
          _errorMessage = 'Please enter username or email.';
          _isLoading = false;
        });
        return;
      }
      
      if (password.isEmpty) {
        setState(() {
          _errorMessage = 'Please enter password.';
          _isLoading = false;
        });
        return;
      }
      
      // Firebase disconnected - use local storage for demo
      // Check if user exists in local storage
      final prefs = await SharedPreferences.getInstance();
      final usersData = prefs.getString('users') ?? '[]';
      final List<dynamic> users = json.decode(usersData);
      
      String email = input;
      String username = input;
      
      // If input is not an email, look up by username
      if (!input.contains('@')) {
        final user = users.cast<Map<String, dynamic>>().firstWhere(
          (user) => user['username'] == input,
          orElse: () => <String, dynamic>{},
        );
        
        if (user.isEmpty) {
          setState(() {
            _errorMessage = 'No user found with that username.';
            _isLoading = false;
          });
          return;
        }
        email = user['email'];
        username = input;
      } else {
        // If input is email, look up username
        final user = users.cast<Map<String, dynamic>>().firstWhere(
          (user) => user['email'] == input,
          orElse: () => <String, dynamic>{},
        );
        
        if (user.isNotEmpty) {
          username = user['username'];
        } else {
          username = input;
        }
      }
      
      // For demo purposes, accept any password if user exists
      // In a real app, you would verify the password
      
      // Success - navigate to dashboard
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => DashboardScreen(username: username, email: email)),
      );
      
    } catch (e) {
      print('Login error: $e'); // For debugging
      setState(() {
        _errorMessage = 'Login failed. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animation background
          Positioned.fill(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0A0A0A), Color(0xFF1A1A1A), Color(0xFF0A0A0A)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Login form
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo and Title
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Colors.tealAccent.withOpacity(0.2), Colors.tealAccent.withOpacity(0.1)],
                            ),
                          ),
                          child: const Icon(
                            Icons.lock_outline,
                            size: 60,
                            color: Colors.tealAccent,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Welcome Back!',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.tealAccent,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Enri',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 48),
                        // Username or Email Field
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.tealAccent.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _usernameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Username or Email',
                              prefixIcon: Icon(Icons.person, color: Colors.tealAccent),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Password Field
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.tealAccent.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline, color: Colors.tealAccent),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  color: Colors.tealAccent,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Error Message
                        if (_errorMessage != null) ...[
                          Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 16),
                        // Forgot Password and Create Account Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) {
                                    final TextEditingController _forgotUserController = TextEditingController();
                                    String? _selectedForgotQuestion;
                                    final TextEditingController _forgotSecAController = TextEditingController();
                                    return StatefulBuilder(
                                      builder: (context, setState) => Dialog(
                                        backgroundColor: Colors.transparent,
                                        child: Container(
                                          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1A1A1A),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(24),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  'Forgot Password',
                                                  style: TextStyle(
                                                    color: Colors.tealAccent,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                Flexible(
                                                  child: SingleChildScrollView(
                                                    child: Column(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        TextField(
                                                          controller: _forgotUserController,
                                                          style: const TextStyle(color: Colors.white),
                                                          decoration: const InputDecoration(
                                                            labelText: 'Email',
                                                            labelStyle: TextStyle(color: Colors.white70),
                                                            border: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 16),
                                                        DropdownButtonFormField<String>(
                                                          value: _selectedForgotQuestion,
                                                          dropdownColor: const Color(0xFF1A1A1A),
                                                          style: const TextStyle(color: Colors.white, fontSize: 14),
                                                          decoration: const InputDecoration(
                                                            labelText: 'Security Question',
                                                            labelStyle: TextStyle(color: Colors.white70),
                                                            border: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: Icon(Icons.security, color: Colors.tealAccent),
                                                          ),
                                                          items: _securityQuestions.map((String question) {
                                                            return DropdownMenuItem<String>(
                                                              value: question,
                                                              child: Text(
                                                                question,
                                                                style: const TextStyle(color: Colors.white, fontSize: 12),
                                                                overflow: TextOverflow.ellipsis,
                                                                maxLines: 2,
                                                              ),
                                                            );
                                                          }).toList(),
                                                          onChanged: (String? newValue) {
                                                            setState(() {
                                                              _selectedForgotQuestion = newValue;
                                                            });
                                                          },
                                                        ),
                                                        const SizedBox(height: 16),
                                                        TextField(
                                                          controller: _forgotSecAController,
                                                          style: const TextStyle(color: Colors.white),
                                                          decoration: const InputDecoration(
                                                            labelText: 'Answer',
                                                            labelStyle: TextStyle(color: Colors.white70),
                                                            border: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: Icon(Icons.question_answer, color: Colors.tealAccent),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                  children: [
                                                    TextButton(
                                                      onPressed: () => Navigator.of(context).pop(),
                                                      child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () async {
                                                        final email = _forgotUserController.text.trim();
                                                        final secQ = _selectedForgotQuestion;
                                                        final secA = _forgotSecAController.text.trim();

                                                        if (email.isEmpty || secQ == null || secA.isEmpty) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('Please fill in all fields.'),
                                                              backgroundColor: Colors.redAccent,
                                                            ),
                                                          );
                                                          return;
                                                        }

                                                        // Firebase disconnected - show demo message
                                                        Navigator.of(context).pop();
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          const SnackBar(
                                                            content: Text('Firebase is disconnected. In a real app, this would retrieve your password from the database.'),
                                                            backgroundColor: Colors.tealAccent,
                                                            duration: Duration(seconds: 3),
                                                          ),
                                                        );
                                                      },
                                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent),
                                                      child: const Text('Show Password', style: TextStyle(color: Colors.black)),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              child: const Text('Forgot Password?', style: TextStyle(color: Colors.tealAccent)),
                            ),
                            TextButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) {
                                    final TextEditingController _newUserController = TextEditingController();
                                    final TextEditingController _newEmailController = TextEditingController();
                                    final TextEditingController _newPassController = TextEditingController();
                                    final TextEditingController _rePassController = TextEditingController();
                                    String? _selectedCreateQuestion;
                                    final TextEditingController _newSecAController = TextEditingController();
                                    bool _obscureNewPassword = true;
                                    bool _obscureRePassword = true;
                                    return StatefulBuilder(
                                      builder: (context, setState) => Dialog(
                                        backgroundColor: Colors.transparent,
                                        child: Container(
                                          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 700),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1A1A1A),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(24),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  'Create Account',
                                                  style: TextStyle(
                                                    color: Colors.tealAccent,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                Flexible(
                                                  child: SingleChildScrollView(
                                                    child: Column(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        TextField(
                                                          controller: _newUserController,
                                                          style: const TextStyle(color: Colors.white),
                                                          decoration: const InputDecoration(
                                                            labelText: 'Username',
                                                            labelStyle: TextStyle(color: Colors.white70),
                                                            border: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: Icon(Icons.person, color: Colors.tealAccent),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 16),
                                                        TextField(
                                                          controller: _newEmailController,
                                                          style: const TextStyle(color: Colors.white),
                                                          decoration: const InputDecoration(
                                                            labelText: 'Email',
                                                            labelStyle: TextStyle(color: Colors.white70),
                                                            border: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: Icon(Icons.email, color: Colors.tealAccent),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 16),
                                                        TextField(
                                                          controller: _newPassController,
                                                          obscureText: _obscureNewPassword,
                                                          style: const TextStyle(color: Colors.white),
                                                          decoration: InputDecoration(
                                                            labelText: 'Password',
                                                            labelStyle: const TextStyle(color: Colors.white70),
                                                            border: const OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: const OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: const OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: const Icon(Icons.lock, color: Colors.tealAccent),
                                                            suffixIcon: IconButton(
                                                              icon: Icon(
                                                                _obscureNewPassword ? Icons.visibility_off : Icons.visibility,
                                                                color: Colors.tealAccent,
                                                              ),
                                                              onPressed: () {
                                                                setState(() {
                                                                  _obscureNewPassword = !_obscureNewPassword;
                                                                });
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 16),
                                                        TextField(
                                                          controller: _rePassController,
                                                          obscureText: _obscureRePassword,
                                                          style: const TextStyle(color: Colors.white),
                                                          decoration: InputDecoration(
                                                            labelText: 'Re-enter Password',
                                                            labelStyle: const TextStyle(color: Colors.white70),
                                                            border: const OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: const OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: const OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: const Icon(Icons.lock_outline, color: Colors.tealAccent),
                                                            suffixIcon: IconButton(
                                                              icon: Icon(
                                                                _obscureRePassword ? Icons.visibility_off : Icons.visibility,
                                                                color: Colors.tealAccent,
                                                              ),
                                                              onPressed: () {
                                                                setState(() {
                                                                  _obscureRePassword = !_obscureRePassword;
                                                                });
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 16),
                                                        DropdownButtonFormField<String>(
                                                          value: _selectedCreateQuestion,
                                                          dropdownColor: const Color(0xFF1A1A1A),
                                                          style: const TextStyle(color: Colors.white, fontSize: 14),
                                                          decoration: const InputDecoration(
                                                            labelText: 'Security Question',
                                                            labelStyle: TextStyle(color: Colors.white70),
                                                            border: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: Icon(Icons.security, color: Colors.tealAccent),
                                                          ),
                                                          items: _securityQuestions.map((String question) {
                                                            return DropdownMenuItem<String>(
                                                              value: question,
                                                              child: Text(
                                                                question,
                                                                style: const TextStyle(color: Colors.white, fontSize: 12),
                                                                overflow: TextOverflow.ellipsis,
                                                                maxLines: 2,
                                                              ),
                                                            );
                                                          }).toList(),
                                                          onChanged: (String? newValue) {
                                                            setState(() {
                                                              _selectedCreateQuestion = newValue;
                                                            });
                                                          },
                                                        ),
                                                        const SizedBox(height: 16),
                                                        TextField(
                                                          controller: _newSecAController,
                                                          style: const TextStyle(color: Colors.white),
                                                          decoration: const InputDecoration(
                                                            labelText: 'Security Answer',
                                                            labelStyle: TextStyle(color: Colors.white70),
                                                            border: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            enabledBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderSide: BorderSide(color: Color(0xFF1A1A1A)),
                                                            ),
                                                            prefixIcon: Icon(Icons.question_answer, color: Colors.tealAccent),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                  children: [
                                                    TextButton(
                                                      onPressed: () => Navigator.of(context).pop(),
                                                      child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () async {
                                                        final username = _newUserController.text.trim();
                                                        final email = _newEmailController.text.trim();
                                                        final password = _newPassController.text;
                                                        final rePassword = _rePassController.text;
                                                        final secQ = _selectedCreateQuestion;
                                                        final secA = _newSecAController.text.trim();

                                                        if (username.isEmpty || email.isEmpty || password.isEmpty || rePassword.isEmpty || secQ == null || secA.isEmpty) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('Please fill in all fields.'),
                                                              backgroundColor: Colors.redAccent,
                                                            ),
                                                          );
                                                          return;
                                                        }
                                                        if (password != rePassword) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('Passwords do not match.'),
                                                              backgroundColor: Colors.redAccent,
                                                            ),
                                                          );
                                                          return;
                                                        }
                                                        // Firebase disconnected - show demo success message
                                                        Navigator.of(context).pop();
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          const SnackBar(
                                                            content: Text('Demo account created! Firebase is disconnected. In a real app, this would create your account in the database. You can now login with empty fields.'),
                                                            backgroundColor: Colors.tealAccent,
                                                            duration: Duration(seconds: 4),
                                                          ),
                                                        );
                                                      },
                                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent),
                                                      child: const Text('Create', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              child: const Text('Create Account', style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Login Button
                        Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.tealAccent, Color(0xFF00BFA5)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.tealAccent.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _isLoading ? null : _login,
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.black)
                                : const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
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
        ],
      ),
    );
  }
} 