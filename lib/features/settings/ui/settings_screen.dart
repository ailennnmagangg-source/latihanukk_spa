import 'package:flutter/material.dart';
import 'package:latihanukk_spa/features/settings/ui/receipt_preview_screen.dart';
import '../../auth/logic/auth_controller.dart';
import '../../../core/constants/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = AuthController();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Pengaturan", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primaryTeal, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: authController.getCurrentUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final userData = snapshot.data;
          final email = userData?['email'] ?? "Email tidak ditemukan";
          final role = userData?['role'] ?? "User";

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Foto diganti Ikon Person sesuai permintaan
                const Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.fieldGrey,
                    child: Icon(Icons.person, size: 60, color: AppColors.primaryTeal),
                  ),
                ),
                const SizedBox(height: 15),
                // Nama/Email diambil dari Database
                Text(
                  email.split('@')[0].toUpperCase(), // Contoh nama dari prefix email
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                ),
                Text(email, style: const TextStyle(color: Colors.grey)),
                
                const SizedBox(height: 30),
                
                // Info Box (Role & Alamat Placeholder)
                // --- UPDATE: LAYER 1 - CONTAINER BIRU BESAR SEBAGAI DASAR ---
                Container(
                  padding: const EdgeInsets.all(12), // Jarak agar kotak putih di dalamnya terlihat rapi
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F3F5), // Warna biru muda dasar yang tidak terpisah
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      // LAYER 2 - KOTAK PUTIH PETUGAS
                      Expanded(
                        child: _buildWhiteInfoCard(
                          "Petugas", 
                          role.toUpperCase(), 
                          Icons.badge_outlined
                        )
                      ),
                      const SizedBox(width: 12), // Pemisah antar kotak putih
                      // LAYER 2 - KOTAK PUTIH ALAMAT
                      Expanded(
                        child: _buildWhiteInfoCard(
                          "Alamat Toko", 
                          "Jl. Diponegoro No. 45 Denpasar, Bali", 
                          Icons.location_on_outlined
                        )
                      ),
                    ],
                  ),
                ),
                // ------------------------------------------------------------
                
                const SizedBox(height: 40),
                const Divider(),

                ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: AppColors.primaryTeal),
                  title: const Text("Download Struk Transaksi"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  tileColor: AppColors.primaryTeal.withOpacity(0.05),
                  onTap: () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const ReceiptPreviewScreen())
                    );
                  },
                ),

                const SizedBox(height: 10), // Jarak antar menu
                
                // Menu Keluar (Hanya Logout saja)
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Keluar", style: TextStyle(color: Colors.red)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  tileColor: Colors.red.withOpacity(0.05),
                  onTap: () => _showLogoutDialog(context, authController),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- FUNGSI BARU: MEMBUAT KOTAK PUTIH TERPISAH DI ATAS DASAR BIRU ---
  Widget _buildWhiteInfoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      height: 75,
      decoration: BoxDecoration(
        color: Colors.white, // Kotak putih terpisah sesuai gambar
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Lingkaran biru kecil untuk ikon di dalam kotak putih
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Color(0xFFE5F3F5),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryTeal),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title, 
                  style: const TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.w500)
                ),
                Text(
                  value, 
                  maxLines: 2, // Agar alamat yang panjang tidak overflow
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthController auth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Center(child: Text("Keluar", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
        content: const Text("Sebelum Anda pergi... Periksa kembali, yakin ingin keluar?", textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.backgroundWhite, 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            child: const Text("Tidak", style: TextStyle(color: AppColors.primaryTeal)),
          ),
          ElevatedButton(
            onPressed: () => auth.logout(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal, 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
            child: const Text("Iya", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}