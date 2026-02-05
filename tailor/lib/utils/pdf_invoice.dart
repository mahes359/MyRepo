import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';

class PdfInvoice {
  static Future<File> generate({
    required String customer,
    required String dressType,
    required Map<String, dynamic> m,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Tailor Invoice',
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Text('Customer: $customer'),
            pw.Text('Dress Type: $dressType'),
            pw.Divider(),
            pw.Text('Measurements', style: const pw.TextStyle(fontSize: 18)),
            pw.Text('Chest: ${m['chest']}'),
            pw.Text('Waist: ${m['waist']}'),
            pw.Text('Hip: ${m['hip']}'),
            pw.Text('Length: ${m['length']}'),
            pw.Text('Sleeve: ${m['sleeve']}'),
          ],
        ),
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
        '${dir.path}/invoice_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }
}
