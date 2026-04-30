import 'package:flutter/material.dart';

class BrandDetailScreen extends StatelessWidget {
  final String brand;
  final List<String> prices;

  const BrandDetailScreen({
    super.key,
    required this.brand,
    required this.prices,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        title: Text(brand),
        backgroundColor: const Color(0xFF1C1C1E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // 🏷 HEADER CARD
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_gas_station,
                  color: Color(0xFF2F80ED),
                  size: 30,
                ),
                const SizedBox(width: 10),
                Text(
                  "$brand Fuel Prices",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ⛽ PRICE CARDS (SAFE)
          _priceCard("Diesel", _safePrice(0)),
          _priceCard("Unleaded 91", _safePrice(1)),
          _priceCard("Premium 95", _safePrice(2)),
          _priceCard("Premium 97/100", _safePrice(3)),
        ],
      ),
    );
  }

  // 🔒 SAFE ACCESS (NO CRASH)
  String _safePrice(int index) {
    if (index < prices.length) {
      return prices[index];
    }
    return "-";
  }

  // 🎨 PRICE CARD UI
  Widget _priceCard(String type, String price) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            type,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            "₱$price",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2F80ED),
            ),
          ),
        ],
      ),
    );
  }
}