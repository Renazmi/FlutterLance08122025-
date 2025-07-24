import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
      String email = input;
      String username = input;
      // If input is not an email, look up by username
      if (!input.contains('@')) {
        final userQuery = await FirebaseFirestore.instance.collection('users').where('username', isEqualTo: input).get();
        if (userQuery.docs.isEmpty) {
          setState(() {
            _errorMessage = 'No user found with that username.';
            _isLoading = false;
          });
          return;
        }
        email = userQuery.docs.first['email'];
        username = input;
      } else {
        // If input is email, look up username
        final userQuery = await FirebaseFirestore.instance.collection('users').where('email', isEqualTo: input).get();
        if (userQuery.docs.isNotEmpty) {
          username = userQuery.docs.first['username'];
        } else {
          username = input;
        }
      }
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: _passwordController.text,
      );
      if (!userCredential.user!.emailVerified) {
        setState(() {
          _errorMessage = 'Please verify your email before logging in.';
        });
        await FirebaseAuth.instance.signOut();
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => DashboardScreen(username: username, email: email)),
      );
    } on FirebaseAuthException catch (e) {
      String errorMsg = e.message ?? 'Login failed.';
      if (e.code == 'invalid-credential' || e.code == 'invalid-email' || e.code == 'user-not-found' || e.code == 'wrong-password') {
        errorMsg = 'Invalid username/email or password, or your verification link has expired. Please try again.';
      }
      setState(() {
        _errorMessage = errorMsg;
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
                                  builder: (context) {
                                    final TextEditingController _forgotUserController = TextEditingController();
                                    final TextEditingController _forgotSecQController = TextEditingController();
                                    final TextEditingController _forgotSecAController = TextEditingController();
                                    return StatefulBuilder(
                                      builder: (context, setState) => AlertDialog(
                                        backgroundColor: const Color(0xFF1A1A1A),
                                        title: const Text('Forgot Password', style: TextStyle(color: Colors.tealAccent)),
                                        content: ConstrainedBox(
                                          constraints: BoxConstraints(maxWidth: 350),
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
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                Row(
                                                  children: [
                                                    Icon(Icons.security, color: Colors.tealAccent),
                                                    const SizedBox(width: 8),
                                                    Flexible(
                                                      child: Text(
                                                        'Security Question',
                                                        style: TextStyle(color: Colors.white70),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 12),
                                                TextField(
                                                  controller: _forgotSecAController,
                                                  style: const TextStyle(color: Colors.white),
                                                  decoration: const InputDecoration(
                                                    labelText: 'Answer',
                                                    labelStyle: TextStyle(color: Colors.white70),
                                                    prefixIcon: Icon(Icons.question_answer, color: Colors.tealAccent),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(context).pop(),
                                            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                                          ),
                                          ElevatedButton(
                                            onPressed: () async {
                                              final email = _forgotUserController.text.trim();
                                              final secQ = _forgotSecQController.text.trim();
                                              final secA = _forgotSecAController.text.trim();

                                              if (email.isEmpty || secQ.isEmpty || secA.isEmpty) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                    content: const Text('Please fill in all fields.', style: TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                return;
                                              }

                                              try {
                                                final doc = await FirebaseFirestore.instance.collection('users').where('email', isEqualTo: email).where('securityQuestion', isEqualTo: secQ).where('securityAnswer', isEqualTo: secA).get();
                                                if (doc.docs.isNotEmpty) {
                                                  final user = doc.docs.first;
                                                  final password = user.data().containsKey('password') ? user['password'] : null;
                                                  if (password != null) {
                                                    showDialog(
                                                      context: context,
                                                      builder: (context) => AlertDialog(
                                                        backgroundColor: const Color(0xFF1A1A1A),
                                                        title: const Text('Password Found', style: TextStyle(color: Colors.tealAccent)),
                                                        content: Text('Your password is: $password', style: const TextStyle(color: Colors.white70)),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () => Navigator.of(context).pop(),
                                                            child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  } else {
                                                    showDialog(
                                                      context: context,
                                                      builder: (context) => AlertDialog(
                                                        backgroundColor: const Color(0xFF1A1A1A),
                                                        title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                        content: const Text('No password found for this account.', style: TextStyle(color: Colors.white70)),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () => Navigator.of(context).pop(),
                                                            child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  }
                                                } else {
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) => AlertDialog(
                                                      backgroundColor: const Color(0xFF1A1A1A),
                                                      title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                      content: const Text('No user found with this email, security question, and answer.', style: TextStyle(color: Colors.white70)),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () => Navigator.of(context).pop(),
                                                          child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }
                                              } catch (e) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                    content: Text(e.toString(), style: const TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent),
                                            child: const Text('Show Password', style: TextStyle(color: Colors.black)),
                                          ),
                                        ],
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
                                  builder: (context) {
                                    final TextEditingController _newUserController = TextEditingController();
                                    final TextEditingController _newEmailController = TextEditingController();
                                    final TextEditingController _newPassController = TextEditingController();
                                    final TextEditingController _rePassController = TextEditingController();
                                    final TextEditingController _newSecQController = TextEditingController();
                                    final TextEditingController _newSecAController = TextEditingController();
                                    return StatefulBuilder(
                                      builder: (context, setState) => AlertDialog(
                                        backgroundColor: const Color(0xFF1A1A1A),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                        title: const Text('Create Account', style: TextStyle(color: Colors.tealAccent, fontSize: 24, fontWeight: FontWeight.bold)),
                                        content: ConstrainedBox(
                                          constraints: BoxConstraints(maxWidth: 350),
                                          child: SingleChildScrollView(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                TextField(
                                                  controller: _newUserController,
                                                  style: const TextStyle(color: Colors.white),
                                                  decoration: const InputDecoration(
                                                    labelText: 'Username',
                                                    labelStyle: TextStyle(color: Colors.white70),
                                                    prefixIcon: Icon(Icons.person, color: Colors.tealAccent),
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                TextField(
                                                  controller: _newEmailController,
                                                  style: const TextStyle(color: Colors.white),
                                                  decoration: const InputDecoration(
                                                    labelText: 'Email',
                                                    labelStyle: TextStyle(color: Colors.white70),
                                                    prefixIcon: Icon(Icons.email, color: Colors.tealAccent),
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                TextField(
                                                  controller: _newPassController,
                                                  obscureText: true,
                                                  style: const TextStyle(color: Colors.white),
                                                  decoration: const InputDecoration(
                                                    labelText: 'Password',
                                                    labelStyle: TextStyle(color: Colors.white70),
                                                    prefixIcon: Icon(Icons.lock, color: Colors.tealAccent),
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                TextField(
                                                  controller: _rePassController,
                                                  obscureText: true,
                                                  style: const TextStyle(color: Colors.white),
                                                  decoration: const InputDecoration(
                                                    labelText: 'Re-enter Password',
                                                    labelStyle: TextStyle(color: Colors.white70),
                                                    prefixIcon: Icon(Icons.lock_outline, color: Colors.tealAccent),
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                Row(
                                                  children: [
                                                    Icon(Icons.security, color: Colors.tealAccent),
                                                    const SizedBox(width: 8),
                                                    Flexible(
                                                      child: Text(
                                                        'Security Question',
                                                        style: TextStyle(color: Colors.white70),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 12),
                                                TextField(
                                                  controller: _newSecAController,
                                                  style: const TextStyle(color: Colors.white),
                                                  decoration: const InputDecoration(
                                                    labelText: 'Security Answer',
                                                    labelStyle: TextStyle(color: Colors.white70),
                                                    prefixIcon: Icon(Icons.question_answer, color: Colors.tealAccent),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        actions: [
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
                                              final secQ = _newSecQController.text.trim();
                                              final secA = _newSecAController.text.trim();

                                              if (username.isEmpty || email.isEmpty || password.isEmpty || rePassword.isEmpty || secQ.isEmpty || secA.isEmpty) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                    content: const Text('Please fill in all fields.', style: TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                return;
                                              }
                                              if (password != rePassword) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                    content: const Text('Passwords do not match.', style: TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                return;
                                              }
                                              // Check if username already exists
                                              final existingUsername = await FirebaseFirestore.instance.collection('users').where('username', isEqualTo: username).get();
                                              final existingEmail = await FirebaseFirestore.instance.collection('users').where('email', isEqualTo: email).get();

                                              if (existingUsername.docs.isNotEmpty) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                    content: const Text('Username already exists.', style: TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                return;
                                              }
                                              if (existingEmail.docs.isNotEmpty) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                    content: const Text('Email already registered. Please log in or use a different email.', style: TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                return;
                                              }

                                              try {
                                                final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
                                                await userCredential.user!.sendEmailVerification();
                                                await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
                                                  'username': username,
                                                  'email': email,
                                                  'securityQuestion': secQ,
                                                  'securityAnswer': secA,
                                                  'password': password, // Save password for demo
                                                });
                                                Navigator.of(context).pop();
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Account Created', style: TextStyle(color: Colors.tealAccent)),
                                                    content: const Text('Account created! Please check your email to verify your account before logging in.', style: TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                await FirebaseAuth.instance.signOut();
                                              } on FirebaseAuthException catch (e) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    backgroundColor: const Color(0xFF1A1A1A),
                                                    title: const Text('Error', style: TextStyle(color: Colors.redAccent)),
                                                    content: Text(e.message ?? 'Failed to create account.', style: const TextStyle(color: Colors.white70)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(context).pop(),
                                                        child: const Text('OK', style: TextStyle(color: Colors.tealAccent)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent),
                                            child: const Text('Create', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                                          ),
                                        ],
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