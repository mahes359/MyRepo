import 'dart:convert';
import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';
import '../../services/pdf_service.dart';

class DeliveryScreen extends StatefulWidget {
  final int orderId;
  const DeliveryScreen({super.key, required this.orderId});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  Map<String, dynamic>? order;

  List<Map<String, dynamic>> priceItems = [];
  double subtotal = 0.0;

  bool applyGst = false;
  double gstPercent = 0.0;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    order = await DBHelper.getOrderById(widget.orderId);

    if (order == null) return;

    // Restore price items
    if (order!['price_details'] != null &&
        order!['price_details'].toString().isNotEmpty) {
      priceItems = List<Map<String, dynamic>>.from(
        jsonDecode(order!['price_details']),
      );
    }

    gstPercent = (order!['gst_percent'] ?? 0).toDouble();
    applyGst = gstPercent > 0;

    _calculateSubtotal();
    setState(() {});
  }

  void _calculateSubtotal() {
    subtotal = priceItems.fold(
      0.0,
      (sum, item) => sum + (item['price'] as num),
    );
  }

  void addPriceItem() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Charge"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Item Name"),
            ),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && priceCtrl.text.isNotEmpty) {
                priceItems.add({
                  "name": nameCtrl.text,
                  "price": double.tryParse(priceCtrl.text) ?? 0.0,
                });
                _calculateSubtotal();
                setState(() {});
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> saveOrder() async {
    await DBHelper.updateOrderPriceDynamic(
      widget.orderId,
      jsonEncode(priceItems),
      subtotal,
      applyGst ? gstPercent : 0.0,
    );

    await _loadOrder();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order saved successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final gstAmount = applyGst ? subtotal * gstPercent / 100 : 0.0;
    final grandTotal = subtotal + gstAmount;

    return Scaffold(
      appBar: AppBar(title: const Text("Delivery & Billing")),
      floatingActionButton: FloatingActionButton(
        onPressed: addPriceItem,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: Text(order!['customer_name']),
                subtitle:
                    Text("${order!['dress_type']} • ${order!['age_group']}"),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: priceItems.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(priceItems[i]['name']),
                  trailing: Text(
                    "₹${(priceItems[i]['price'] as num).toStringAsFixed(2)}",
                  ),
                ),
              ),
            ),
            SwitchListTile(
              title: const Text("Apply GST"),
              value: applyGst,
              onChanged: (v) => setState(() => applyGst = v),
            ),
            if (applyGst)
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "GST %"),
                onChanged: (v) =>
                    setState(() => gstPercent = double.tryParse(v) ?? 0),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Grand Total",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("₹${grandTotal.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 18, color: Colors.green)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveOrder,
                    child: const Text("SAVE"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await saveOrder(); // ensure latest data
                      PDFService.generateOrderBill(order!);
                    },
                    child: const Text("PDF"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
