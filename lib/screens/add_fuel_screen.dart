import 'package:flutter/material.dart';
import '../models/fuel.dart';
import '../services/database_service.dart';

class AddFuelScreen extends StatefulWidget {
  final Fuel? fuel;
  const AddFuelScreen({super.key, this.fuel});

  @override
  State<AddFuelScreen> createState() => _AddFuelScreenState();
}

class _AddFuelScreenState extends State<AddFuelScreen> {
  final priceController = TextEditingController();
  String selectedType = 'Gasoline (91)';
  DateTime selectedDate = DateTime.now();

  final types = ['Gasoline (91)', 'Gasoline (95)', 'Diesel', 'Premium Diesel'];

  @override
  void initState() {
    super.initState();
    // Pre-fill data if we are EDITING an existing record
    if (widget.fuel != null) {
      selectedType = widget.fuel!.type;
      priceController.text = widget.fuel!.price.toString();
      selectedDate = widget.fuel!.date;
    }
  }

  Future<void> save() async {
    // 1. Validation: Convert text to double safely
    final price = double.tryParse(priceController.text);
    
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid price")),
      );
      return;
    }

    // 2. Create the Fuel object
    final fuel = Fuel(
      id: widget.fuel?.id, // Keeps the ID if editing, null if new
      type: selectedType,
      price: price,
      date: selectedDate,
    );

    // 3. Database Operation
    try {
      if (widget.fuel == null) {
        await DatabaseService.instance.insertFuel(fuel);
      } else {
        await DatabaseService.instance.updateFuel(fuel);
      }
      
      if (!mounted) return;
      Navigator.pop(context, true); // Send 'true' back to refresh the list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.fuel == null ? "Add Fuel Log" : "Edit Log"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Styled Dropdown
            const Text("Fuel Type", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selectedType,
                  items: types.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => selectedType = v!),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Styled Price Input
            const Text("Price per Liter", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                prefixText: "₱ ",
                hintText: "0.00",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Date Picker Row
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Date of Refuel", style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("${selectedDate.year}-${selectedDate.month}-${selectedDate.day}"),
              trailing: const Icon(Icons.calendar_month, color: Color(0xFF2D31FA)),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2024),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => selectedDate = picked);
              },
            ),

            const SizedBox(height: 40),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton(
                onPressed: save,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("SAVE RECORD", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}