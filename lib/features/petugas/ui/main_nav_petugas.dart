import 'package:flutter/material.dart';
import 'package:latihanukk_spa/core/constants/app_colors.dart';
import 'package:latihanukk_spa/features/admin/ui/product_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../product/data/product_model.dart';

class MainNavKasir extends StatefulWidget {
  const MainNavKasir({super.key});

  @override
  State<MainNavKasir> createState() => _MainNavKasirState();
}

class _MainNavKasirState extends State<MainNavKasir> {
  // Variabel untuk filter dan pencarian
  String selectedCategory = "Semua";
  String searchQuery = "";
  final List<String> categories = ["Semua", "Body Care", "Face Care", "Hair Care", "Aromaterapi"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        elevation: 0,
        leadingWidth: 55,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryTeal,
            child: Icon(Icons.person, size: 20, color: Colors.white),
          ),
        ),
        title: const Text(
          'Kasir Dashboard',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.primaryTeal),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildSearchBar(),
          const SizedBox(height: 20),
          _buildCategoryFilter(),
          const SizedBox(height: 10),
          // Menampilkan daftar produk
          Expanded(child: _buildProductGrid()),
        ],
      ),
    );
  }

  // Widget Search Bar (Sama dengan Admin)
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
        decoration: InputDecoration(
          hintText: "Cari produk disini",
          prefixIcon: const Icon(Icons.search),
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
        ),
      ),
    );
  }

  // Widget Filter Kategori (Sama dengan Admin)
  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        padding: const EdgeInsets.only(left: 20),
        itemBuilder: (context, index) {
          bool isSelected = selectedCategory == categories[index];
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = categories[index]),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryTeal : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? AppColors.primaryTeal : Colors.grey[300]!),
              ),
              child: Center(
                child: Text(
                  categories[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Widget Grid Produk (Tanpa tombol edit/hapus)
  Widget _buildProductGrid() {
    var query = Supabase.instance.client.from('produk').select();

    if (selectedCategory != "Semua") {
      query = query.eq('kategori', selectedCategory);
    }
    if (searchQuery.isNotEmpty) {
      query = query.ilike('namaproduk', '%$searchQuery%');
    }

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: query,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Produk tidak ditemukan."));
        }

        final data = snapshot.data!;
        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75, // Disesuaikan sedikit karena tidak ada tombol edit
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final product = Product.fromMap(data[index]);

            return ProductCard(
              item: product,
              isAdmin: false, // <-- Kunci utama: Kasir tidak melihat tombol edit/hapus
              onEdit: () {}, 
              onDelete: () {},
            );
          },
        );
      },
    );
  }
}