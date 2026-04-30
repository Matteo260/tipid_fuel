import 'package:flutter/material.dart';
import 'dart:async'; 
import 'dart:math';  

class FuelScreen extends StatefulWidget {
  const FuelScreen({super.key});

  @override
  State<FuelScreen> createState() => _FuelScreenState();
}

class _FuelScreenState extends State<FuelScreen> {
  Timer? _priceTimer;
  final Random _random = Random();

  // --- UPDATED LOGO PATHS PARA SA ASSETS FOLDER MO ---
  final List<Map<String, dynamic>> _allBrands = [
    {
      "name": "Shell", 
      "prices": ["132.00", "102.00", "107.00", "112.00"], 
      "logo": "assets/logos/shell.png", 
      "isMajor": true
    },
    {
      "name": "Petron", 
      "prices": ["131.00", "101.00", "106.00", "111.00"], 
      "logo": "assets/logos/petron.png", 
      "isMajor": true
    },
    {
      "name": "Caltex", 
      "prices": ["133.00", "103.00", "108.00", "113.00"], 
      "logo": "assets/logos/caltex.png", 
      "isMajor": true
    },
    {
      "name": "Seaoil", 
      "prices": ["129.00", "99.00", "104.00"], 
      "logo": "assets/logos/seaoil.png", 
      "isMajor": false
    },
    {
      "name": "Unioil", 
      "prices": ["128.00", "98.00", "103.00"], 
      "logo": "assets/logos/unioil.png", 
      "isMajor": false
    },
    {
      "name": "Phoenix", 
      "prices": ["129.50", "99.50", "104.50"], 
      "logo": "assets/logos/phoenix.png", 
      "isMajor": false
    },
    {
      "name": "Cleanfuel", 
      "prices": ["127.00", "97.50", "102.50"], 
      "logo": "assets/logos/cleanfuel.png", 
      "isMajor": false
    },
    {
      "name": "Jetti", 
      "prices": ["127.50", "98.00", "103.00"], 
      "logo": "assets/logos/jetti.png", 
      "isMajor": false
    },
  ];

  List<Map<String, dynamic>> _foundBrands = [];

  @override
  void initState() {
    super.initState();
    _foundBrands = _allBrands;
    _priceTimer = Timer.periodic(const Duration(hours: 1), (timer) {
      _simulatePriceMovement();
    });
  }

  @override
  void dispose() {
    _priceTimer?.cancel();
    super.dispose();
  }

  void _simulatePriceMovement() {
    setState(() {
      for (var brand in _allBrands) {
        List<String> updatedPrices = [];
        for (var priceStr in brand['prices']) {
          double currentPrice = double.tryParse(priceStr) ?? 0.0;
          double change = (_random.nextDouble() * 0.2) - 0.1;
          updatedPrices.add((currentPrice + change).toStringAsFixed(2));
        }
        brand['prices'] = updatedPrices;
      }
      _foundBrands = List.from(_foundBrands);
    });
  }

  void _runFilter(String enteredKeyword) {
    setState(() {
      _foundBrands = _allBrands
          .where((brand) => brand["name"].toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D31FA),
        elevation: 0,
        title: const Text("Fuel Stations", 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15), 
                borderRadius: BorderRadius.circular(15)
              ),
              child: TextField(
                onChanged: (v) => _runFilter(v),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Search brands...", 
                  hintStyle: TextStyle(color: Colors.white60), 
                  border: InputBorder.none, 
                  icon: Icon(Icons.search, color: Colors.white)
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _simulatePriceMovement();
          await Future.delayed(const Duration(seconds: 1));
        },
        child: _foundBrands.isEmpty 
          ? const Center(child: Text("No brands found."))
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              children: [
                if (_foundBrands.any((b) => b['isMajor'])) ...[
                  const Text("Major Brands", 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 12),
                  ..._foundBrands.where((b) => b['isMajor']).map((b) => _buildCard(b)).toList(),
                ],
                const SizedBox(height: 25),
                if (_foundBrands.any((b) => !b['isMajor'])) ...[
                  const Text("Independent Brands", 
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 12),
                  ..._foundBrands.where((b) => !b['isMajor']).map((b) => _buildCard(b)).toList(),
                ],
                const SizedBox(height: 100),
              ],
            ),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> b) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          // --- UPDATED: Image.asset ANG GAMIT PARA SA LOCAL FILES ---
          leading: Container(
            width: 50,
            height: 50,
            padding: const EdgeInsets.all(5), 
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset(
                b['logo'],
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Kung may mali sa path o filename, ito ang lilitaw
                  return const Icon(Icons.local_gas_station, color: Colors.grey);
                },
              ),
            ),
          ),
          title: Text(b['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          subtitle: Text("Starts at ₱${b['prices'][1]}", 
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 10),
              child: Column(
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 15),
                  _row("Diesel", b['prices'][0]),
                  const SizedBox(height: 8),
                  _row("Unleaded 91", b['prices'][1]),
                  const SizedBox(height: 8),
                  _row("Premium 95", b['prices'][2]),
                  if (b['prices'].length > 3) ...[
                    const SizedBox(height: 8),
                    _row("Premium 97", b['prices'][3]),
                  ],
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween, 
      children: [
        Text(label, style: const TextStyle(color: Colors.black87)), 
        Text("₱$price", 
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D31FA)))
      ]
    );
  }
}