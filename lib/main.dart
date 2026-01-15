import 'package:flutter/material.dart';
import 'package:latihanukk_spa/features/admin/ui/main_nav_admin.dart';
import 'package:latihanukk_spa/features/petugas/ui/main_nav_petugas.dart';
import 'package:latihanukk_spa/features/settings/ui/settings_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Mengimport halaman-halaman yang sudah dibuat agar bisa didaftarkan di route
import 'features/auth/ui/splash_screen.dart';
import 'features/auth/ui/login_screen.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi koneksi ke database Supabase
  await Supabase.initialize(
    url: 'https://ifakoajwcpxesmtefiew.supabase.co', // Ganti dengan URL projectmu
    anonKey: 'sb_publishable_i_DyClvkTXdNlk2BhXiNFQ_evArTmNL',       // Ganti dengan Key projectmu
  );
  
  // Fungsi utama yang menjalankan aplikasi pertama kali
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Menghilangkan label "Debug" merah di pojok kanan atas simulator
      debugShowCheckedModeBanner: false, 
      title: 'Calm Spa POS',
      
      // Menentukan rute mana yang dibuka pertama kali saat app dijalankan
      initialRoute: '/', 
      
      // Daftar "Alamat" atau Navigasi yang ada di dalam aplikasi
      routes: {
        // Jika alamatnya '/', tampilkan SplashScreen
        '/': (context) => const SplashScreen(),
        
        // Jika alamatnya '/login', tampilkan LoginScreen
        '/login': (context) => const LoginScreen(),

        '/admin_home': (context) => const MainNavAdmin(),   // Halaman Utama Admin
        '/kasir_home': (context) => const MainNavKasir(), // Halaman Utama Kasir
        '/settings': (context) => const SettingsScreen(), // hlaman settings
      },
    );
  }
}