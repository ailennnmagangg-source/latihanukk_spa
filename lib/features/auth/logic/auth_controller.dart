import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

class AuthController {
  final supabase = Supabase.instance.client;

  // Fungsi utama untuk Login
  Future<String?> login(BuildContext context, String email, String password) async {
  try {
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;

    if (user != null) {
      final userData = await supabase
          .from('users')
          .select('role')
          .eq('id', user.id)
          .single();

      String role = userData['role'];

      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin_home');
      } else {
        Navigator.pushReplacementNamed(context, '/kasir_home');
      }
      return null; // Berhasil
    }
    return "Terjadi kesalahan tidak diketahui";
  } catch (e) {
    return e.toString(); // Mengembalikan pesan error
  }
}

  // Fungsi untuk mendapatkan data user yang sedang login
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      final data = await supabase
          .from('users')
          .select('email, role') // Ambil email dan role dari tabel users
          .eq('id', user.id)
          .single();
      return data;
    }
    return null;
  }

  // Fungsi Logout
  Future<void> logout(BuildContext context) async {
    await supabase.auth.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }
}