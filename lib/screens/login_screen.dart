import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import '../services/auth_service.dart';
import 'main_shell.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final userController = TextEditingController();
  final passController = TextEditingController();
  bool _isLoading = false;

  // ✅ UPDATED LOGIC: Checking against local storage
  void _handleLogin() async {
    if (userController.text.isNotEmpty && passController.text.isNotEmpty) {
      setState(() {
        _isLoading = true;
      });

      // Realistic delay for the panel
      await Future.delayed(const Duration(milliseconds: 1500));

      // --- LOCAL AUTH CHECK ---
      final prefs = await SharedPreferences.getInstance();
      String? savedUser = prefs.getString('user_name');
      String? savedPass = prefs.getString('user_password');

      // Checking if input matches saved data
      if (userController.text == savedUser && passController.text == savedPass) {
        
        // Save "Logged In" state for the next session
        await prefs.setBool('isLoggedIn', true);
        await AuthService.login(userController.text);
        
        setState(() {
          _isLoading = false;
        });

        if (!mounted) return;
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      } else {
        // Wrong credentials or not yet signed up
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid Username or Password! Please Sign Up first."),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill in all fields"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. LOGO SECTION (No more circle/bilog)
              Image.asset(
                'assets/logos/logo.png', 
                height: 100,
                width: 100,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.local_gas_station, size: 80, color: Color(0xFF2D31FA)),
              ),
              
              const SizedBox(height: 20),
              
              // 2. APP TITLE
              const Text(
                "TipidFuel", 
                style: TextStyle(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              
              const SizedBox(height: 40),
              
              // 3. USERNAME FIELD (Clean style)
              TextField(
                controller: userController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  labelText: "Username",
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.person, color: Color(0xFF2D31FA)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
              
              const SizedBox(height: 15),
              
              // 4. PASSWORD FIELD
              TextField(
                controller: passController,
                obscureText: true,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  labelText: "Password",
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.lock, color: Color(0xFF2D31FA)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // 5. LOGIN BUTTON (Solid Blue)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: FilledButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2D31FA),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: _isLoading 
                    ? const SizedBox(
                        height: 20, 
                        width: 20, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      ) 
                    : const Text("LOGIN", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              
              const SizedBox(height: 15),
              
              // 6. SIGN UP LINK
              TextButton(
                onPressed: _isLoading ? null : () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => const SignupScreen()),
                ),
                child: const Text(
                  "Don't have an account? Sign Up",
                  style: TextStyle(color: Color(0xFF2D31FA)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}  