import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io'; 
import 'package:fl_chart/fl_chart.dart'; 
import '../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _displayName = "Acido";
  double _totalSpending = 0.0; 
  List<Map<String, dynamic>> _recentLogs = []; 
  String? _profilePicPath;
  Map<String, double> _stationData = {};

  @override
  void initState() {
    super.initState();
    _loadSyncData(); // Initial data fetch from local storage
  }

  // Reload data every time the screen is displayed to ensure sync
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadSyncData();
  }

  // Fetch and synchronize data from SharedPreferences
  Future<void> _loadSyncData() async {
    final prefs = await SharedPreferences.getInstance();
    String name = await AuthService.getUsername();
    double total = prefs.getDouble('total_spending') ?? 0.0;
    String? picPath = prefs.getString('profile_pic_path');
    
    String? logsString = prefs.getString('fuel_logs');
    List<Map<String, dynamic>> logs = [];
    if (logsString != null) {
      List<dynamic> decoded = json.decode(logsString);
      logs = List<Map<String, dynamic>>.from(decoded);
    }

    // Process data for the Pie Chart by grouping logs by station
    Map<String, double> tempStationData = {};
    for (var log in logs) {
      String station = log['station'] ?? 'Others'; 
      tempStationData[station] = (tempStationData[station] ?? 0) + 1;
    }

    if (mounted) {
      setState(() {
        _displayName = name;
        _totalSpending = total;
        _profilePicPath = picPath;
        _recentLogs = logs.take(5).toList(); // Show top 5 latest logs
        _stationData = tempStationData; 
      });
    }
  }

  // Handle swipe-to-delete logic for home screen logs
  void _handleDeleteRecent(int index) async {
    final prefs = await SharedPreferences.getInstance();
    String? logsString = prefs.getString('fuel_logs');
    
    if (logsString != null) {
      List<dynamic> allLogs = json.decode(logsString);
      allLogs.removeAt(index); // Remove item from the full list

      // Save updated list back to memory
      await prefs.setString('fuel_logs', json.encode(allLogs));

      // Recalculate total spending for accuracy
      double newTotal = allLogs.fold(0.0, (sum, item) => sum + (item['price'] as double));
      await prefs.setDouble('total_spending', newTotal);

      _loadSyncData(); // Trigger local state refresh
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Entry deleted"), duration: Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: RefreshIndicator(
        onRefresh: _loadSyncData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(), // User greeting and total spending card

              const SizedBox(height: 25),

              // --- 1. STATION LOYALTY (Analytics on Top) ---
              _buildSectionTitle("Station Loyalty"),
              const SizedBox(height: 15),
              _buildLoyaltyChart(),

              const SizedBox(height: 25),

              // --- 2. CHEAPEST GASOLINE ---
              _buildSectionTitle("Cheapest Gasoline"),
              const SizedBox(height: 15),
              _buildCheapestGasList(),

              const SizedBox(height: 25),

              // --- 3. RECENT ACTIVITY (History at Bottom) ---
              _buildSectionTitle("Recent Activity"),
              const SizedBox(height: 10),
              _buildRecentActivityList(),

              const SizedBox(height: 120), // Spacing for Floating Action Button
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  Widget _buildLoyaltyChart() {
    if (_stationData.isEmpty) {
      return const Center(child: Text("No data for chart", style: TextStyle(color: Colors.grey)));
    }

    final List<Color> chartColors = [
      const Color(0xFF4B56FF), Colors.redAccent, Colors.yellow[700]!, Colors.greenAccent, Colors.orangeAccent,
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: _stationData.entries.map((entry) {
                  int index = _stationData.keys.toList().indexOf(entry.key);
                  return PieChartSectionData(
                    color: chartColors[index % chartColors.length],
                    value: entry.value,
                    title: "", 
                    radius: 40,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 15,
            runSpacing: 10,
            children: _stationData.entries.map((entry) {
              int index = _stationData.keys.toList().indexOf(entry.key);
              double percentage = (entry.value / _stationData.values.reduce((a, b) => a + b)) * 100;
              return _buildLegendItem(
                chartColors[index % chartColors.length],
                entry.key,
                "${percentage.toStringAsFixed(0)}%"
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityList() {
    if (_recentLogs.isEmpty) {
      return const Center(child: Text("No records yet."));
    }
    return Column(
      children: _recentLogs.asMap().entries.map((entry) {
        int index = entry.key;
        var log = entry.value;
        return Dismissible(
          key: Key(log['id'].toString()),
          direction: DismissDirection.endToStart,
          onDismissed: (direction) => _handleDeleteRecent(index),
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          child: _buildActivityTile(
            "${log['type']} (${log['station'] ?? 'N/A'})", 
            "₱${(log['price'] as num).toDouble().toStringAsFixed(2)} • ${log['date']}"
          ),
        );
      }).toList(),
    );
  }

  // Reusable component for the Legend items
  Widget _buildLegendItem(Color color, String label, String percent) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(width: 4),
        Text(percent, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _buildHeader() {
    return Stack(
      children: [
        Container(
          height: 200,
          decoration: const BoxDecoration(
            color: Color(0xFF4B56FF),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 60, left: 25, right: 25),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white24,
                backgroundImage: _profilePicPath != null ? FileImage(File(_profilePicPath!)) : null,
                child: _profilePicPath == null ? const Icon(Icons.person, color: Colors.white) : null,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Hey, $_displayName!", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const Text("Monitoring your fuel expenses", style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 130, left: 20, right: 20),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFF1F4F8), borderRadius: BorderRadius.circular(15)),
                  child: const Icon(Icons.account_balance_wallet, color: Color(0xFF4B56FF)),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Total Fuel Spending", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text("₱${_totalSpending.toStringAsFixed(2)}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheapestGasList() {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        children: [
          _buildCheapestCard("Unleaded 91", "₱97.50", "Cleanfuel", Colors.green),
          _buildCheapestCard("Diesel", "₱127.00", "Cleanfuel", Colors.blue),
          _buildCheapestCard("Premium 95", "₱102.50", "Cleanfuel", Colors.red),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Align(
        alignment: Alignment.centerLeft, 
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
      ),
    );
  }

  Widget _buildCheapestCard(String type, String price, String station, Color color) {
    return Container(
      width: 140, margin: const EdgeInsets.only(right: 15), padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(type, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(price, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(station, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
        const Text("📉 Rollback", style: TextStyle(fontSize: 9, color: Colors.green)),
      ]),
    );
  }

  Widget _buildActivityTile(String type, String subtitle) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const CircleAvatar(backgroundColor: Color(0xFFF1F4F8), child: Icon(Icons.local_gas_station, color: Colors.grey, size: 20)),
          const SizedBox(width: 15),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(type, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}