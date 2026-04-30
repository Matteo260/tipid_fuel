import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Added for gallery access
import 'package:shared_preferences/shared_preferences.dart'; // Added for local storage
import 'dart:io'; // Added to handle File objects
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 1. Text Controllers for user profile data
  final nameController = TextEditingController();
  final emailController = TextEditingController(text: "acido@fueltrack.ph");
  final vehicleController = TextEditingController(text: "Toyota Vios (GAS)");
  final capacityController = TextEditingController(text: "42"); // Added for Tank Capacity (Liters)

  // State variable to store the local path of the profile image
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _loadCurrentName();
    _loadProfileData(); // Updated to load both image and tank capacity
  }

  // Fetch the current username from local storage (SharedPreferences)
  Future<void> _loadCurrentName() async {
    String name = await AuthService.getUsername();
    if (mounted) {
      setState(() {
        nameController.text = name;
      });
    }
  }

  // Load the profile image path and tank capacity from SharedPreferences
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _imagePath = prefs.getString('profile_pic_path');
      capacityController.text = prefs.getString('tank_capacity') ?? "42";
    });
  }

  // New function: Remove profile picture and revert to default icon
  Future<void> _removeImage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_pic_path'); // Delete path from storage
    setState(() {
      _imagePath = null;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile picture removed.")),
    );
  }

  // Shows a menu to either pick a new image or remove the current one
  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            if (_imagePath != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _removeImage();
                },
              ),
          ],
        ),
      ),
    );
  }

  // Function to open gallery, pick an image, and save its path for syncing
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_pic_path', image.path);

      setState(() {
        _imagePath = image.path;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile picture updated successfully!")),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    vehicleController.dispose();
    capacityController.dispose(); // Dispose the new controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text(
          "Edit Profile", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        automaticallyImplyLeading: false, 
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            // 2. Profile Picture Section
            Center(
              child: Stack(
                children: [
                  GestureDetector(
                    onTap: _showPickerOptions, // Trigger the new selection menu
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF2D31FA),
                        image: _imagePath != null 
                          ? DecorationImage(
                              image: FileImage(File(_imagePath!)), 
                              fit: BoxFit.cover
                            )
                          : null,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2D31FA).withOpacity(0.2),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: _imagePath == null 
                        ? const Icon(Icons.person, size: 60, color: Colors.white)
                        : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showPickerOptions, 
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                        ),
                        child: const Icon(Icons.edit_rounded, color: Color(0xFF2D31FA), size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),

            // 3. Editable Input Fields
            _buildInputField("Full Name", Icons.person_outline, nameController),
            _buildInputField("Email Address", Icons.email_outlined, emailController),
            _buildInputField("Vehicle Type", Icons.directions_car_outlined, vehicleController),
            _buildInputField("Tank Capacity (Liters)", Icons.ev_station_outlined, capacityController), // New Field Added

            const SizedBox(height: 40),

            // 4. Update Profile Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  // Sync updated name and tank capacity
                  await AuthService.setUsername(nameController.text);
                  await prefs.setString('tank_capacity', capacityController.text);
                  
                  if (!mounted) return;
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Profile Updated Successfully!"),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  FocusScope.of(context).unfocus(); 
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2D31FA),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("SAVE CHANGES", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            
            const SizedBox(height: 15),

            // 5. Logout Option
            TextButton(
              onPressed: () async {
                await AuthService.logout();
                if (!mounted) return;
                
                Navigator.pushAndRemoveUntil(
                  context, 
                  MaterialPageRoute(builder: (_) => const LoginScreen()), 
                  (route) => false,
                );
              },
              child: const Text(
                "LOGOUT", 
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, IconData icon, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          border: InputBorder.none,
          icon: Icon(icon, color: const Color(0xFF2D31FA).withOpacity(0.7)),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}