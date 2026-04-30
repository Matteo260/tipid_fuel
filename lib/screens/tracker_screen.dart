import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // Required for JSON encoding/decoding

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  List<Map<String, dynamic>> _allLogs = [];
  final _amountController = TextEditingController();
  final _literController = TextEditingController();
  String _selectedType = "Unleaded 91";
  
  // List of available Gas Stations for selection
  final List<String> _stations = ["Petron", "Shell", "Caltex", "Seaoil", "Cleanfuel", "Jetti"];
  String _selectedStation = "Petron"; 

  @override
  void initState() {
    super.initState();
    _loadLogs(); // Fetch saved logs on screen initialization
  }

  // PERSISTENCE LOGIC: Load logs from local memory
  Future<void> _loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? logsString = prefs.getString('fuel_logs');
    if (logsString != null) {
      setState(() {
        _allLogs = List<Map<String, dynamic>>.from(json.decode(logsString));
      });
    }
  }

  // PERSISTENCE LOGIC: Save logs and update global total spending
  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save the entire list as a JSON string
    await prefs.setString('fuel_logs', json.encode(_allLogs));
    
    // Recalculate total spending for the dashboard cards
    double total = _allLogs.fold(0.0, (sum, item) => sum + (item['price'] as double));
    await prefs.setDouble('total_spending', total);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _literController.dispose();
    super.dispose();
  }

  // BUSINESS LOGIC: Calculate liters based on the selected fuel's price
  void _calculateLiters(String value, StateSetter setModalState) {
    if (value.isEmpty) {
      setModalState(() => _literController.clear());
      return;
    }
    double amount = double.tryParse(value) ?? 0;
    double pricePerLiter = 102.00; 

    // Pricing conditions
    if (_selectedType == "Diesel") pricePerLiter = 132.00;
    if (_selectedType == "Unleaded 91") pricePerLiter = 102.00;
    if (_selectedType == "Premium 95") pricePerLiter = 107.00;
    if (_selectedType == "Premium 97") pricePerLiter = 112.00;

    setModalState(() {
      double computed = amount / pricePerLiter;
      _literController.text = computed.toStringAsFixed(2);
    });
  }

  void _handleAddNewLog(Map<String, dynamic> newLog) {
    setState(() {
      _allLogs.insert(0, newLog); // Insert at the top of the list
    });
    _saveLogs(); // Persist to storage
  }

  void _handleDeleteLog(int index) {
    setState(() {
      _allLogs.removeAt(index);
    });
    _saveLogs(); // Update storage after deletion
  }

  @override
  Widget build(BuildContext context) {
    double totalSpent = _allLogs.fold(0.0, (sum, item) => sum + (item['price'] as double));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Fuel History", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      // FAB adjusted to stay above the Bottom Navigation Bar
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: FloatingActionButton(
          onPressed: () => _showAddSheet(context),
          backgroundColor: const Color(0xFF2D31FA),
          shape: const CircleBorder(),
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
      body: Column(
        children: [
          _buildTotalCard(totalSpent),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("All Activity", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          Expanded(
            child: _allLogs.isEmpty 
              ? const Center(child: Text("No records found.", style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _allLogs.length,
                  itemBuilder: (context, i) {
                    final log = _allLogs[i];
                    return Dismissible(
                      key: Key(log['id'].toString()),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _handleDeleteLog(i),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: _buildLogTile(log),
                    );
                  },
                ),
          ),
          const SizedBox(height: 110), // Safe area for navigation notch
        ],
      ),
    );
  }

  Widget _buildTotalCard(double total) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2D31FA), Color(0xFF5D60FF)]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: const Color(0xFF2D31FA).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Accumulated Spending", style: TextStyle(color: Colors.white70)),
          Text("₱${total.toStringAsFixed(2)}", 
            style: const TextStyle(color: Colors.white, fontSize: 35, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildLogTile(Map<String, dynamic> log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFF1F4F8),
            child: Icon(Icons.local_gas_station, color: Color(0xFF2D31FA)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Station name now appears alongside the fuel type
                Text("${log['type']} (${log['station']})", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("${log['liters']}L • ${log['date']}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text("₱${(log['price'] as num).toDouble().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  // Form to input new fuel data
  void _showAddSheet(BuildContext context) {
    _amountController.clear();
    _literController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 25, left: 25, right: 25,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Add Fuel Log", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // GAS STATION DROPDOWN
                  DropdownButtonFormField<String>(
                    value: _selectedStation,
                    decoration: InputDecoration(
                      labelText: "Select Station",
                      prefixIcon: const Icon(Icons.store, color: Color(0xFF2D31FA)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    items: _stations.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (val) => setModalState(() => _selectedStation = val!),
                  ),
                  const SizedBox(height: 15),

                  // FUEL TYPE DROPDOWN
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: InputDecoration(
                      labelText: "Fuel Type",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    items: ["Diesel", "Unleaded 91", "Premium 95", "Premium 97"]
                        .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (val) {
                      setModalState(() => _selectedType = val!);
                      _calculateLiters(_amountController.text, setModalState);
                    },
                  ),
                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          onChanged: (val) => _calculateLiters(val, setModalState),
                          decoration: InputDecoration(
                            labelText: "Amount (₱)",
                            prefixText: "₱ ",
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
                            labelText: "Liters (Auto)",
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
                      onPressed: () {
                        if (_amountController.text.isEmpty) return;
                        _handleAddNewLog({
                          "id": DateTime.now().millisecondsSinceEpoch,
                          "type": _selectedType,
                          "station": _selectedStation, // Save station data for Pie Chart analytics
                          "price": double.parse(_amountController.text),
                          "liters": double.parse(_literController.text),
                          "date": "Apr 18", 
                        });
                        Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2D31FA),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text("SAVE LOG & COMPUTE", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        );
      },
    );
  }
}