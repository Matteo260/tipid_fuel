import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  final List<Map<String, dynamic>> logs;
  final List<Map<String, dynamic>> allBrands; // Live data galing MainShell
  final Function(int) onDelete;

  const DashboardScreen({
    super.key,
    required this.logs,
    required this.onDelete,
    required this.allBrands, // Ginawa nating part ng constructor
  });

  // --- LOGIC: HANAPIN ANG PINAKAMURA LIVE ---
  Map<String, String> _getCheapest(int priceIndex) {
    if (allBrands.isEmpty) return {"price": "0.00", "station": "N/A"};

    // Hahanapin nito ang brand na may lowest price sa specific index (0=Diesel, 1=U91, 2=P95)
    var cheapestBrand = allBrands.reduce((a, b) {
      double priceA = double.tryParse(a['prices'][priceIndex]) ?? 999.0;
      double priceB = double.tryParse(b['prices'][priceIndex]) ?? 999.0;
      return priceA < priceB ? a : b;
    });

    return {
      "price": cheapestBrand['prices'][priceIndex],
      "station": cheapestBrand['name'],
    };
  }

  @override
  Widget build(BuildContext context) {
    // AUTO-COMPUTE TOTAL
    double totalSpent = logs.fold(0.0, (sum, item) => sum + (item['price'] as double));

    // Kuhanin ang cheapest values base sa live data
    final cheapU91 = _getCheapest(1); 
    final cheapDiesel = _getCheapest(0);
    final cheapP95 = _getCheapest(2);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 25),
            _buildSpendingCard(totalSpent: totalSpent),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
              child: Text("Cheapest Gasoline", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            // LIVE SYNCED PRICE ROW
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 25, right: 10),
              child: Row(
                children: [
                  _priceCard("Unleaded 91", "₱${cheapU91['price']}", Colors.green, cheapU91['station']!),
                  _priceCard("Diesel", "₱${cheapDiesel['price']}", Colors.blue, cheapDiesel['station']!),
                  _priceCard("Premium 95", "₱${cheapP95['price']}", Colors.red, cheapP95['station']!),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
              child: Text("Recent Activity", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            
            logs.isEmpty 
              ? const Center(child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text("No logs yet", style: TextStyle(color: Colors.grey)),
                ))
              : Column(
                  children: logs.take(3).toList().asMap().entries.map((entry) {
                    int index = entry.key;
                    Map<String, dynamic> log = entry.value;
                    
                    return Dismissible(
                      key: Key(log['id'].toString()),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => onDelete(index),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
                        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.delete_outline, color: Colors.white),
                      ),
                      child: _buildRecentSummary(log),
                    );
                  }).toList(),
                ),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 25, right: 25, bottom: 40),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF2D31FA), Color(0xFF5D60FF)]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white, size: 30),
          ),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hey, Acido!", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              Text("Monitoring your fuel expenses", style: TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingCard({required double totalSpent}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: const Color(0xFF2D31FA).withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF2D31FA), size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Total Fuel Spending", style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text("₱${totalSpent.toStringAsFixed(2)}", 
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceCard(String type, String price, Color color, String station) {
    return Container(
      width: 145,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(20), 
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Text(type, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          const SizedBox(height: 5),
          Text(price, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 4),
          // STATION NAME NA NAG-UUPDATE KUSA
          Text(station, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.blueGrey)),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.trending_down, color: Colors.green, size: 14),
              Text(" Cheapest", style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSummary(Map<String, dynamic> log) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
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
            child: Icon(Icons.history, color: Colors.orangeAccent, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log['type'], style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("₱${log['price']} • ${log['date']}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}