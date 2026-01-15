import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../product/data/product_model.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  String? selectedCategory;
  File? _imageFile; // Menyimpan file gambar baru
  bool _isLoading = false;

  XFile? _pickedFile; 
  Uint8List? _webImage; // Untuk menyimpan bytes gambar di Web

  final List<String> categories = ["Body Care", "Face Care", "Hair Care", "Aromaterapi"];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(text: widget.product.price.toInt().toString());
    _stockController = TextEditingController(text: widget.product.stok.toString());
    selectedCategory = widget.product.category;
  }

  // Fungsi mengambil gambar dari Galeri
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() {
          _webImage = bytes;
          _pickedFile = image;
        });
      } else {
        setState(() {
          _pickedFile = image;
        });
      }
    }
  }

  Future<void> _updateProduct() async {
    setState(() => _isLoading = true);
    try {
      String imageUrl = widget.product.imageUrl;

      if (_pickedFile != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final path = 'product_images/$fileName';
        
        // Gunakan uploadBinary untuk mendukung Web dan Mobile
        final bytes = await _pickedFile!.readAsBytes();
        
        await Supabase.instance.client.storage
            .from('product_images')
            .uploadBinary(path, bytes); // Pakai uploadBinary
            
        imageUrl = Supabase.instance.client.storage.from('product_images').getPublicUrl(path);
      }

      // Update data di Tabel (sama seperti sebelumnya)
      await Supabase.instance.client.from('produk').update({
        'namaproduk': _nameController.text,
        'harga': int.parse(_priceController.text.replaceAll(RegExp(r'[^0-9]'), '')),
        'stok': int.parse(_stockController.text),
        'kategori': selectedCategory,
        'gambarurl': imageUrl,
      }).eq('produkid', widget.product.id!);

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      print("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.primaryTeal),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Edit Produk", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // IMAGE PICKER SECTION
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          image: DecorationImage(
                            image: _pickedFile != null 
                              ? (kIsWeb 
                                  ? MemoryImage(_webImage!) 
                                  : FileImage(File(_pickedFile!.path)) as ImageProvider)
                              : NetworkImage(widget.product.imageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: const CircleAvatar(
                            backgroundColor: AppColors.primaryTeal,
                            radius: 18,
                            child: Icon(Icons.edit, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                _buildLabel("Nama Produk"),
                _buildTextField(_nameController, "Nama Produk"),
                _buildLabel("Kategori"),
                _buildDropdown(),
                _buildLabel("Harga"),
                _buildTextField(_priceController, "Harga", isNumber: true, prefix: "Rp. "),
                _buildLabel("Stok"),
                _buildTextField(_stockController, "Stok", isNumber: true),
                const SizedBox(height: 40),
                // BUTTONS
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Colors.grey[100],
                          side: BorderSide.none,
                        ),
                        child: const Text("Batal", style: TextStyle(color: Colors.black)),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _updateProduct,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: AppColors.primaryTeal,
                        ),
                        child: const Text("Simpan", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
    );
  }

  // --- UI COMPONENTS ---
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {bool isNumber = false, String? prefix}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          prefixText: prefix,
          hintText: hint,
          filled: true,
          fillColor: Colors.grey[50], // Sesuai warna di gambar kamu
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primaryTeal),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: DropdownButtonFormField<String>(
        value: selectedCategory,
        icon: const Icon(Icons.arrow_drop_up, size: 30), // Sesuai gambar kamu
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(horizontal: 15),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (val) => setState(() => selectedCategory = val),
      ),
    );
  }
}