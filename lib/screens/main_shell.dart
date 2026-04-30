import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'home_screen.dart';
import 'fuel_screen.dart';
import 'tracker_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // ✅ Application screens maintained in a list for indexed navigation
  final List<Widget> _screens = [
    const HomeScreen(),
    const FuelScreen(),
    const TrackerScreen(),
    const ProfileScreen(),
  ];

  // ✅ Method to trigger the Fuel Log Modal and refresh UI on close
  void _showAddLogSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Required for rounded corner styling
      builder: (context) {
        return const AddFuelLogBottomSheet(); 
      },
    ).then((_) {
      // Refresh state to ensure Home and Logs screens update data immediately
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ Ensures the UI resizes when the keyboard appears in the modal
      resizeToAvoidBottomInset: true,

      // ✅ Smooth fade transition when switching between tabs
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeIn,
        switchOutCurve: Curves.easeOut,
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),

      // ✅ Central Floating Action Button (FAB)
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddLogSheet,
        backgroundColor: const Color(0xFF2D31FA),
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      
      // Dock the FAB in the center of the bottom bar
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // ✅ Navigation Bar with a notch for the FAB
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        clipBehavior: Clip.antiAlias,
        child: NavigationBar(
          elevation: 0, 
          backgroundColor: Colors.white,
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          indicatorColor: const Color(0xFF2D31FA).withOpacity(0.12),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: Color(0xFF2D31FA)),
              label: "Home",
            ),
            NavigationDestination(
              icon: Icon(Icons.local_gas_station_outlined),
              selectedIcon: Icon(Icons.local_gas_station, color: Color(0xFF2D31FA)),
              label: "Fuel",
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history, color: Color(0xFF2D31FA)),
              label: "Logs",
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: Color(0xFF2D31FA)),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ Bottom Sheet Component for adding fuel entries
class AddFuelLogBottomSheet extends StatefulWidget {
  const AddFuelLogBottomSheet({super.key});

  @override
  State<AddFuelLogBottomSheet> createState() => _AddFuelLogBottomSheetState();
}

class _AddFuelLogBottomSheetState extends State<AddFuelLogBottomSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _literController = TextEditingController();
  String _selectedType = "Unleaded 91";
  String _selectedStation = "Petron";
  final List<String> _stations = ["Petron", "Shell", "Caltex", "Seaoil", "Cleanfuel", "Jetti"];

  // Logic to dynamically calculate liters based on price input
  void _calculateLiters(String value) {
    if (value.isEmpty) {
      _literController.clear();
      return;
    }
    double amount = double.tryParse(value) ?? 0;
    // Dynamic pricing check
    double price = (_selectedType == "Diesel") ? 132.0 : 102.0; 
    setState(() {
      _literController.text = (amount / price).toStringAsFixed(2);
    });
  }

  // Save entry to SharedPreferences and refresh global spending
  Future<void> _saveEntry() async {
    if (_amountController.text.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final String? logsString = prefs.getString('fuel_logs');
    List<Map<String, dynamic>> logs = [];
    
    if (logsString != null) {
      logs = List<Map<String, dynamic>>.from(json.decode(logsString));
    }

    final newEntry = {
      "id": DateTime.now().millisecondsSinceEpoch,
      "type": _selectedType,
      "station": _selectedStation,
      "price": double.parse(_amountController.text),
      "liters": double.parse(_literController.text),
      "date": "Apr 18", // You can update this to use a proper DateFormat later
    };

    logs.insert(0, newEntry);
    await prefs.setString('fuel_logs', json.encode(logs));
    
    // Update global total spending key
    double total = logs.fold(0.0, (sum, item) => sum + (item['price'] as double));
    await prefs.setDouble('total_spending', total);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      padding: EdgeInsets.only(
        top: 25, left: 25, right: 25,
        // Adjusts padding so the keyboard doesn't hide the Save button
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Add Fuel Log", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          
          DropdownButtonFormField<String>(
            value: _selectedStation,
            decoration: InputDecoration(
              labelText: "Select Station",
              prefixIcon: const Icon(Icons.store, color: Color(0xFF2D31FA)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            ),
            items: _stations.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (val) => setState(() => _selectedStation = val!),
          ),
          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            value: _selectedType,
            decoration: InputDecoration(
              labelText: "Fuel Type",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            ),
            items: ["Diesel", "Unleaded 91", "Premium 95"]
                .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (val) {
              setState(() => _selectedType = val!);
              _calculateLiters(_amountController.text);
            },
          ),
          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  onChanged: _calculateLiters,
                  decoration: InputDecoration(
                    labelText: "Amount (₱)",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _literController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "Liters",
                    filled: true,
                    fillColor: const Color(0xFF2D31FA).withOpacity(0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: FilledButton(
              onPressed: _saveEntry,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2D31FA),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("SAVE LOG & COMPUTE", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}