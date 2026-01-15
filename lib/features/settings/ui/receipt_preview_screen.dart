import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'transaction_pdf_service.dart';

class ReceiptPreviewScreen extends StatelessWidget {
  const ReceiptPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Warna latar belakang teal sesuai gambar
      backgroundColor: const Color(0xFF3D7E91), 
      appBar: AppBar(
        title: const Text(
          "Detail Transaksi", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.transparent, // Membuat AppBar menyatu dengan background
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          // Ikon < tipis sesuai desain
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              // Memberikan jarak agar kertas struk terlihat melayang
              margin: const EdgeInsets.symmetric(horizontal: 35, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.white, // Kertas struk putih
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PdfPreview(
                  // PERBAIKAN 1: Gunakan scrollViewDecoration untuk warna latar belakang widget
                  scrollViewDecoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                  
                  build: (format) => TransactionPdfService.generateDummyReceipt(),
                  
                  useActions: false,       
                  allowPrinting: false,    
                  allowSharing: false,     
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  
                  padding: const EdgeInsets.all(0), 
                  maxPageWidth: 600,

                  // PERBAIKAN 2: Gunakan boxShadow (kosongkan) untuk menghilangkan garis abu-abu di pinggir
                  pdfPreviewPageDecoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [], // Menggunakan boxShadow, bukan shadows
                  ),
                  
                  // Opsional: Pastikan loading tetap putih
                  loadingWidget: const Center(
                    child: CircularProgressIndicator(color: Color(0xFF3D7E91)),
                  ),
                ),
              ),
            ),
          ),
          
          // TOMBOL DOWNLOAD PDF (Biru Muda)
          Padding(
            padding: const EdgeInsets.fromLTRB(35, 10, 35, 40),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () async {
                  final pdfData = await TransactionPdfService.generateDummyReceipt();
                  await Printing.sharePdf(bytes: pdfData, filename: 'struk_calm.pdf');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB2D8E5), // Biru muda sesuai gambar
                  foregroundColor: const Color(0xFF3D7E91), // Warna teks teal
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Download PDF", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}