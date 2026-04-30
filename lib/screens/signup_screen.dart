import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final userController = TextEditingController();
  final passController = TextEditingController();
  
  bool _isRegistering = false;

  // ✅ UPDATED LOGIC: Saving data locally
  void _handleSignup() async {
    if (userController.text.isNotEmpty && passController.text.isNotEmpty) {
      setState(() {
        _isRegistering = true; 
      });

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      // --- LOCAL SAVE START ---
      final prefs = await SharedPreferences.getInstance();
      
      // I-save ang credentials gamit ang parehong keys sa Login screen
      await prefs.setString('user_name', userController.text);
      await prefs.setString('user_password', passController.text);
      // --- LOCAL SAVE END ---

      await AuthService.login(userController.text);
      
      if (!mounted) return;

      setState(() {
        _isRegistering = false; 
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Account created successfully! Please log in."),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating, // Para mas modern tignan
        ),
      );

      // Balik sa Login Screen
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill in all fields"),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2D31FA)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          children: [
            const Icon(Icons.person_add_alt_1, size: 80, color: Color(0xFF2D31FA)),
            const SizedBox(height: 20),
            const Text(
              "Join FuelTrack", 
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Monitor prices and save more.", 
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            
            TextField(
              controller: userController,
              enabled: !_isRegistering,
              decoration: InputDecoration(
                labelText: "Choose Username",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.account_circle, color: Color(0xFF2D31FA)),
              ),
            ),
            const SizedBox(height: 15),
            
            TextField(
              controller: passController,
              obscureText: true,
              enabled: !_isRegistering,
              decoration: InputDecoration(
                labelText: "Create Password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF2D31FA)),
              ),
            ),
            const SizedBox(height: 30),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton(
                onPressed: _isRegistering ? null : _handleSignup,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2D31FA),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _isRegistering 
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text("SIGN UP", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}