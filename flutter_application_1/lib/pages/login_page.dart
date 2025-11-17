import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../main.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isAdminEmail(String email) {
    return email.trim().endsWith('@example.com');
  }

  void login() {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi semua field dulu!')),
      );
      return;
    }

    final role = isAdminEmail(email) ? 'admin' : 'siswa';
    final user = UserModel(username: email, role: role);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainPage(user: user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔹 Tidak ada AppBar, tampilan clean dengan ikon besar di tengah
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🔹 Ikon besar di bagian atas
              const Icon(
                Icons.account_circle_rounded,
                size: 100,
                color: Color(0xFF0D1B2A), // Biru tua elegan
              ),

              const SizedBox(height: 16),

              // 🔹 Judul halaman
              const Text(
                'Login',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D1B2A),
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 24),

              // 🔹 Input Email
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(
                    Icons.email_rounded,
                    color: Color(0xFF415A77),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 Input Password
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(
                    Icons.lock_rounded,
                    color: Color(0xFF415A77),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 🔹 Tombol Login
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D1B2A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'LOGIN',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 🔹 Teks kecil untuk navigasi ke Register
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                  );
                },
                child: const Text(
                  'Belum punya akun? Daftar di sini.',
                  style: TextStyle(color: Color(0xFF415A77)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
