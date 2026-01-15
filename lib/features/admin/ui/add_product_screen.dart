import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  
  String? _selectedCategory;
  XFile? _imageFile;
  bool _isLoading = false;

  final List<String> categories = ["Body Care", "Face Care", "Hair Care","Aromaterapi"];

  // --- STYLE INPUT DENGAN ERROR BORDER ---
  InputDecoration _inputStyle(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF2F2F2),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      // Border standar
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      // Border saat ada error (Teks Merah)
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = pickedFile);
    }
  }

  Future<void> _saveProduct() async {
    // 1. PERUBAHAN DI SINI: Memicu validasi teks merah di bawah input
    if (!_formKey.currentState!.validate()) {
      return; 
    }

    // Validasi khusus foto (karena foto tidak punya validator bawaan Form)
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silakan pilih foto produk!")),
      );
      return;
    }

    setState(() => _isLoading = true);
    final supabase = Supabase.instance.client;

    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final imagePath = 'public/$fileName';
      
      if (kIsWeb) {
        final bytes = await _imageFile!.readAsBytes();
        await supabase.storage.from('product_images').uploadBinary(
          imagePath, 
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
      } else {
        await supabase.storage.from('product_images').upload(
          imagePath, 
          File(_imageFile!.path),
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
      }

      final String imageUrl = supabase.storage.from('product_images').getPublicUrl(imagePath);

      await supabase.from('produk').insert({
        'namaproduk': _nameController.text,
        'kategori': _selectedCategory,
        'harga': int.parse(_priceController.text),
        'stok': int.parse(_stockController.text),
        'gambarurl': imageUrl,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Produk Berhasil Ditambahkan!")));
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Tambah Produk", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white, 
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF3D7E91), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- BOX UPLOAD FOTO ---
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 140, height: 140,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6E4E9),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: _imageFile == null
                            ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.upload_sharp, color: Color(0xFF3D7E91), size: 40),
                                  SizedBox(height: 5),
                                  Text("Upload File", style: TextStyle(color: Color(0xFF3D7E91), fontWeight: FontWeight.w500)),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: kIsWeb 
                                  ? Image.network(_imageFile!.path, fit: BoxFit.cover) 
                                  : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // --- INPUT NAMA (PERUBAHAN: TextFormField + Validator) ---
                  const Text("Nama Produk", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController, 
                    decoration: _inputStyle("Masukkan nama produk"),
                    validator: (value) => (value == null || value.isEmpty) ? "Nama produk wajib diisi" : null,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // --- INPUT KATEGORI (Validator) ---
                  const Text("Kategori", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: _inputStyle("Pilih kategori"),
                    items: categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val),
                    validator: (value) => value == null ? "Silakan pilih kategori" : null,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // --- INPUT HARGA (PERUBAHAN: TextFormField + Validator) ---
                  const Text("Harga", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _priceController, 
                    keyboardType: TextInputType.number, 
                    decoration: _inputStyle("Masukkan harga produk"),
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Harga tidak boleh kosong";
                      if (int.tryParse(value) == null) return "Gunakan format angka";
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // --- INPUT STOK (PERUBAHAN: TextFormField + Validator) ---
                  const Text("Stok", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _stockController, 
                    keyboardType: TextInputType.number, 
                    decoration: _inputStyle("Masukkan stok produk"),
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Stok tidak boleh kosong";
                      if (int.tryParse(value) == null) return "Gunakan format angka";
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // --- TOMBOL SIMPAN ---
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3D7E91),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _saveProduct,
                      child: const Text("Simpan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  )
                ],
              ),
            ),
          ),
    );
  }
}