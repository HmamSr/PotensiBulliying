import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../main.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isAdminEmail(String email) {
    return email.trim().endsWith('@example.com');
  }

  void register() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom harus diisi')),
      );
      return;
    }

    final role = isAdminEmail(email) ? 'admin' : 'siswa';
    final newUser = UserModel(username: name, role: role);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Akun $role berhasil dibuat untuk $name')),
    );

    Future.delayed(const Duration(milliseconds: 700), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainPage(user: newUser)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // 🔹 Isi utama halaman
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🔹 Ikon pengguna besar
              const Icon(
                Icons.person_add_alt_1_rounded,
                size: 100,
                color: Color(0xFF0D1B2A),
              ),
              const SizedBox(height: 16),

              // 🔹 Judul halaman
              const Text(
                'Register',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D1B2A),
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 24),

              // 🔹 Input Nama Lengkap
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(
                    Icons.person_rounded,
                    color: Color(0xFF0D1B2A),
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 🔹 Input Email
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(
                    Icons.email_rounded,
                    color: Color(0xFF0D1B2A),
                  ),
                  border: OutlineInputBorder(),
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
                    color: Color(0xFF0D1B2A),
                  ),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // 🔹 Tombol Daftar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D1B2A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'DAFTAR',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 🔹 Link ke Login
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                },
                child: const Text(
                  'Sudah punya akun? Login.',
                  style: TextStyle(color: Color(0xFF0D1B2A)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
