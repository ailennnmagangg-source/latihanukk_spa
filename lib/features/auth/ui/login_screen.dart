import 'package:flutter/material.dart';
import 'package:latihanukk_spa/features/auth/logic/auth_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_assets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authController = AuthController();
  final _formKey = GlobalKey<FormState>();

  // Variabel untuk menampung pesan error dari Supabase/Controller
  String? _emailError;
  String? _passwordError;
  bool _obscureText = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              // Logo
              Center(
                child: Image.asset(
                  AppAssets.logoCalm, 
                  height: 150,
                  color: AppColors.primaryTeal,
                ),
              ),
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  "Login",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                ),
              ),
              const SizedBox(height: 30),
              const Text("Halo!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
              const Text("Masuk untuk mulai mengelola transaksi Spa Anda.", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),
              
              // Input Email
              _buildLabel("Email"),
              _buildTextField(
                hint: "Masukkan alamat email Anda",
                controller: _emailController,
                validator: (value) {
                  if (value == null || value.isEmpty) return "Email tidak boleh kosong";
                  return _emailError; // Menampilkan error "Email salah" jika ada
                },
              ),

              const SizedBox(height: 20),

              // Input Kata Sandi
              _buildLabel("Kata Sandi"),
              _buildTextField(
                hint: "Masukkan kata sandi Anda",
                controller: _passwordController,
                isPassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) return "Kata sandi tidak boleh kosong";
                  return _passwordError; // Menampilkan error "Password salah" jika ada
                },
              ),
              
              const SizedBox(height: 40),
              
              // Tombol Masuk
              SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      onPressed: () async {
  // 1. Reset error setiap kali tombol ditekan
  setState(() {
    _emailError = null;
    _passwordError = null;
  });

  if (_formKey.currentState!.validate()) {
    // 2. Panggil controller dan ambil hasilnya
    final String? errorResult = await _authController.login(
      context, 
      _emailController.text.trim(), 
      _passwordController.text.trim()
    );

    // 3. Jika ada error, tampilkan di bawah kotak input
    if (errorResult != null) {
      setState(() {
        _emailError = "Periksa kembali email Anda";
        _passwordError = "Kata sandi salah atau tidak terdaftar";
      });
      // Trigger agar pesan merah muncul
      _formKey.currentState!.validate();
    }
  }
},
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryTeal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
      child: const Text("Masuk", style: TextStyle(color: Colors.white, fontSize: 16)),
    ),
  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
    );
  }

  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return Focus(
      onFocusChange: (hasFocus) => setState(() {}),
      child: Builder(
        builder: (context) {
          final hasFocus = Focus.of(context).hasFocus;
          
          return TextFormField(
            controller: controller,
            validator: validator,
            // 5. Reset error saat user mulai mengetik ulang agar form tidak 'terkunci'
            onChanged: (value) {
              if (_emailError != null || _passwordError != null) {
                setState(() {
                  _emailError = null;
                  _passwordError = null;
                });
                _formKey.currentState!.validate();
              }
            },
            style: const TextStyle(
              color: AppColors.primaryTeal,
              fontWeight: FontWeight.bold,
              fontSize: 14
            ),
            obscureText: isPassword ? _obscureText : false,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: hasFocus ? AppColors.fieldFocus : AppColors.fieldGrey,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.fieldGrey, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primaryTeal, width: 2),
              ),
              // Styling saat Error
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.red, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              suffixIcon: isPassword 
                ? IconButton(
                    icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscureText = !_obscureText),
                  ) 
                : null,
            ),
          );
        }
      ),
    );
  }
}