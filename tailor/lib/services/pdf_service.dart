import 'dart:convert'; // ✅ REQUIRED
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PDFService {
  static Future<void> generateOrderBill(Map<String, dynamic> order) async {
    final pdf = pw.Document();

    // ================= LOAD LOGO =================
    Uint8List? logo;
    try {
      logo = (await rootBundle.load("assets/logo.png")).buffer.asUint8List();
    } catch (_) {}

    // ================= BILL NUMBER =================
    final billNo = "BILL-${10000 + Random().nextInt(90000)}";

    // ================= PRICE DETAILS =================
    final List<Map<String, dynamic>> items = order['price_details'] != null &&
            order['price_details'].toString().isNotEmpty
        ? List<Map<String, dynamic>>.from(jsonDecode(order['price_details']))
        : [];

    final double subtotal = (order['total_price'] ?? 0).toDouble();

    // ================= GST (OPTIONAL) =================
    final double gstPercent =
        (order['gst_percent'] ?? 0).toDouble(); // 🔥 NOT HARDCODED
    final double gstAmount = subtotal * gstPercent / 100;
    final double grandTotal = subtotal + gstAmount;

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(20),
        build: (_) => [
          // ================= HEADER =================
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              if (logo != null) pw.Image(pw.MemoryImage(logo), height: 60),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    "TAILOR SHOP",
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text("Bill No: $billNo"),
                  pw.Text("Date: ${DateTime.now().toString().split(' ')[0]}"),
                ],
              )
            ],
          ),

          pw.SizedBox(height: 20),

          // ================= CUSTOMER =================
          pw.Text("Customer: ${order['customer_name']}"),
          pw.Text("Phone: ${order['phone']}"),
          pw.Text("Address: ${order['address']}"),
          pw.Divider(),

          // ================= ORDER =================
          pw.Text("Dress Type: ${order['dress_type']}"),
          pw.Text("Age Group: ${order['age_group']}"),
          pw.Text("Worker: ${order['worker_name'] ?? 'Admin'}"),
          pw.Text("Delivery Date: ${order['delivery_date']}"),

          pw.SizedBox(height: 20),

          // ================= PRICE TABLE =================
          pw.Text(
            "Price Breakdown",
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),

          items.isEmpty
              ? pw.Text("No price details added.")
              : pw.Table.fromTextArray(
                  headers: ["Item", "Price (₹)"],
                  data: items
                      .map((e) => [
                            e['name'],
                            "₹${(e['price'] as num).toStringAsFixed(2)}"
                          ])
                      .toList(),
                ),

          pw.SizedBox(height: 20),

          // ================= TOTAL =================
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text("Subtotal: ₹${subtotal.toStringAsFixed(2)}"),

                // ✅ SHOW GST ONLY IF APPLICABLE
                if (gstPercent > 0)
                  pw.Text(
                    "GST (${gstPercent.toStringAsFixed(0)}%): ₹${gstAmount.toStringAsFixed(2)}",
                  ),

                pw.SizedBox(height: 8),

                pw.Text(
                  "Grand Total: ₹${grandTotal.toStringAsFixed(2)}",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 30),

          // ================= FOOTER =================
          pw.Center(
            child: pw.Text(
              "Thank you for choosing us!",
              style: const pw.TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
    );
  }
}
