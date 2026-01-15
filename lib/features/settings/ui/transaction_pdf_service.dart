import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class TransactionPdfService {
  static Future<Uint8List> generateDummyReceipt() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80, // Format struk thermal
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text("calm", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.Text("Jl. Diponegoro No. 45, Denpasar, Bali"),
              pw.Text("088999000777"),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Tanggal"),
                  pw.Text("12 Jan 2026 | 20:30"),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Nomor Struk"),
                  pw.Text("SEP010920301230"),
                ],
              ),
              pw.Divider(),
              // Item Dummy
              _buildPdfItem("Body Wash", "2 x 50.000", "100.000"),
              _buildPdfItem("Face Care", "1 x 75.000", "75.000"),
              pw.Divider(),
              _buildPdfItem("Subtotal", "", "175.000"),
              _buildPdfItem("Pajak", "", "2.000"),
              pw.Text("Total: Rp. 177.000", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text("Terima kasih telah berbelanja!", style: pw.TextStyle(fontSize: 10)),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildPdfItem(String name, String qty, String total) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(name),
              if (qty.isNotEmpty) pw.Text(qty, style: const pw.TextStyle(fontSize: 8)),
            ],
          ),
          pw.Text("Rp. $total"),
        ],
      ),
    );
  }
}