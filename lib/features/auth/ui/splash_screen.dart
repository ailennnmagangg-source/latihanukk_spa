import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Menjalankan timer 3 detik sebelum pindah halaman
    Future.delayed(const Duration(seconds: 5), () {
      // Pindah ke rute '/login' dan menghapus halaman splash dari tumpukan (stack)
      Navigator.pushReplacementNamed(context, '/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryTeal, // Warna latar teal penuh
      body: Center(
        child: Image.asset(AppAssets.logoCalm, width: 300), // Logo di tengah layar
      ),
    );
  }
}