import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with YOUR web config
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyCYUSbH2itVbyhXDM8V_vFds5pn3eunAAs",
      authDomain: "activity-fac75.firebaseapp.com",
      projectId: "activity-fac75",
      storageBucket: "activity-fac75.firebasestorage.app",
      messagingSenderId: "794083943086",
      appId: "1:794083943086:web:30b6b3170273a01502433f",
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Auth Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const AuthScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  User? _currentUser;
  bool _isLoading = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _checkCurrentUser();
  }

  void _checkCurrentUser() {
    setState(() {
      _currentUser = _auth.currentUser;
      if (_currentUser != null) {
        _message = 'Welcome back!';
      }
    });
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter email and password');
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      setState(() {
        _currentUser = userCredential.user;
        _message = '✅ Login successful!';
      });

      _emailController.clear();
      _passwordController.clear();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        _showMessage('❌ No user found with this email');
      } else if (e.code == 'wrong-password') {
        _showMessage('❌ Wrong password');
      } else if (e.code == 'invalid-email') {
        _showMessage('❌ Invalid email format');
      } else {
        _showMessage('❌ Error: ${e.message}');
      }
    } catch (e) {
      _showMessage('❌ Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter email and password');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters');
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      setState(() {
        _currentUser = userCredential.user;
        _message = '✅ Account created successfully!';
      });

      _emailController.clear();
      _passwordController.clear();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        _showMessage('❌ Email already in use');
      } else if (e.code == 'weak-password') {
        _showMessage('❌ Password is too weak');
      } else if (e.code == 'invalid-email') {
        _showMessage('❌ Invalid email format');
      } else {
        _showMessage('❌ Error: ${e.message}');
      }
    } catch (e) {
      _showMessage('❌ Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
      setState(() {
        _currentUser = null;
        _message = '✅ Signed out successfully';
        _emailController.clear();
        _passwordController.clear();
      });
    } catch (e) {
      _showMessage('❌ Error signing out: $e');
    }
  }

  void _showMessage(String message) {
    setState(() {
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentUser != null ? 'Welcome!' : 'Firebase Auth'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Firebase Status
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      const Text(
                        'Firebase Status',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _currentUser != null
                                ? Icons.check_circle
                                : Icons.cloud,
                            color: _currentUser != null
                                ? Colors.green
                                : Colors.blue,
                            size: 30,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _currentUser != null
                                ? 'Authenticated'
                                : 'Connected',
                            style: TextStyle(
                              color: _currentUser != null
                                  ? Colors.green
                                  : Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Project: activity-fac75',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // User Info Section
              if (_currentUser != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.verified_user,
                          size: 60, color: Colors.green),
                      const SizedBox(height: 10),
                      const Text(
                        'Logged in as:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _currentUser!.email!,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout),
                        label: const Text('SIGN OUT'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Divider(),
                const SizedBox(height: 20),
                const Text(
                  'Switch Account:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
              ],

              // Login Form
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        _currentUser == null
                            ? 'Sign In / Sign Up'
                            : 'New Login',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email),
                          hintText: 'user@example.com',
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.lock),
                          hintText: 'min. 6 characters',
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 25),
                      if (_isLoading)
                        const CircularProgressIndicator()
                      else
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _signIn,
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                ),
                                child: const Text('SIGN IN'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _signUp,
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                ),
                                child: const Text('SIGN UP'),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              // Message Display
              const SizedBox(height: 20),
              if (_message.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: _message.contains('❌')
                        ? Colors.red.shade50
                        : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _message.contains('❌')
                          ? Colors.red.shade100
                          : Colors.green.shade100,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _message.contains('❌')
                            ? Icons.error_outline
                            : Icons.check_circle,
                        color:
                            _message.contains('❌') ? Colors.red : Colors.green,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _message.replaceAll('✅', '').replaceAll('❌', ''),
                          style: TextStyle(
                            color: _message.contains('❌')
                                ? Colors.red[800]
                                : Colors.green[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Firebase Info
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Firebase Authentication Active!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('• Real user accounts'),
                    Text('• Secure authentication'),
                    Text('• Data stored in Firebase'),
                    Text('• Works on Chrome/Edge'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
