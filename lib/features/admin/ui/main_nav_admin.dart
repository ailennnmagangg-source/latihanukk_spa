import 'package:flutter/material.dart';
import 'package:latihanukk_spa/core/constants/app_colors.dart';
import 'package:latihanukk_spa/features/admin/ui/delete_confirm_dialog.dart';
import 'package:latihanukk_spa/features/admin/ui/edit_product_screen.dart' show EditProductScreen;
import 'package:latihanukk_spa/features/admin/ui/product_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../product/data/product_model.dart';
import 'add_product_screen.dart';

// ... import tetap sama

class MainNavAdmin extends StatefulWidget {
  const MainNavAdmin({super.key});

  @override
  State<MainNavAdmin> createState() => _MainNavAdminState();
}

class _MainNavAdminState extends State<MainNavAdmin> {
  String selectedCategory = "Semua";
  // 1. TAMBAHKAN variabel searchQuery
  String searchQuery = ""; 
  
  final List<String> categories = [
    "Semua",
    "Body Care",
    "Face Care",
    "Hair Care",
    "Aromaterapi"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.primaryTeal),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildSearchBar(),
          const SizedBox(height: 20),
          _buildCategoryFilter(),
          const SizedBox(height: 10),
          Expanded(
            child: _buildProductGrid(),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 50.0, right: 15),
        child: FloatingActionButton(
          backgroundColor: AppColors.primaryTeal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddProductScreen()),
            );
            setState(() {});
          },
          child: const Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  // 2. PERBAIKI Search Bar dengan onChanged dan onSubmitted
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        textInputAction: TextInputAction.search, // Ubah tombol enter jadi ikon cari
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
        onSubmitted: (value) {
          setState(() {
            searchQuery = value;
          });
        },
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

  // Widget Filter Kategori (Tetap sama)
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
            onTap: () {
              setState(() {
                selectedCategory = categories[index];
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryTeal : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primaryTeal : Colors.grey[300]!,
                ),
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

  // 3. PERBAIKI Grid Produk agar memproses searchQuery
  Widget _buildProductGrid() {
    // Gunakan fungsi internal agar FutureBuilder selalu mendapat Future yang segar
    Future<List<Map<String, dynamic>>> fetchProducts() async {
      var query = Supabase.instance.client.from('produk').select();

      if (selectedCategory != "Semua") {
        query = query.eq('kategori', selectedCategory);
      }
      
      // Tambahkan filter pencarian
      if (searchQuery.isNotEmpty) {
        query = query.ilike('namaproduk', '%$searchQuery%');
      }

      return await query;
    }

    return FutureBuilder<List<Map<String, dynamic>>>(
      // Key ditambahkan agar widget benar-benar refresh saat filter berubah
      key: ValueKey(searchQuery + selectedCategory),
      future: fetchProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primaryTeal));
        }

        if (snapshot.hasError) {
          return Center(child: Text("Terjadi Kesalahan: ${snapshot.error}"));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Produk tidak ditemukan."));
        }

        final data = snapshot.data!;

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.68,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final product = Product.fromMap(data[index]);

            return ProductCard(
              item: product,
              isAdmin: true,
              onEdit: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProductScreen(product: product),
                  ),
                );
                if (result == true) {
                  setState(() {});
                }
              },
              onDelete: () {
                showDialog(
                  context: context,
                  builder: (context) => DeleteConfirmDialog(
                    product: product,
                    onDeleted: () {
                      setState(() {}); 
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}