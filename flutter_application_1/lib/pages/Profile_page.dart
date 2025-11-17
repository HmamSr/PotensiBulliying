import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  final UserModel user;

  const ProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = user.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        centerTitle: true,
        backgroundColor: isAdmin ? Colors.deepPurple : Colors.blue,
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              
              // Avatar
              CircleAvatar(
                radius: 50,
                backgroundColor:
                    isAdmin ? Colors.deepPurple.shade100 : Colors.blue.shade100,
                child: Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.person,
                  size: 60,
                  color: isAdmin ? Colors.deepPurple : Colors.blue,
                ),
              ),
              const SizedBox(height: 20),

              // Username
              Text(
                user.username,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Role
              Text(
                user.role.toUpperCase(),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 30),

              // ======== MENU TAMBAHAN ========

              _menuButton(
                icon: Icons.email_outlined,
                label: "Ganti Email",
                color: Colors.blue,
                onTap: () => _showChangeEmailDialog(context),
              ),

              const SizedBox(height: 12),

              _menuButton(
                icon: Icons.lock_outline,
                label: "Ganti Password",
                color: Colors.orange,
                onTap: () => _showChangePasswordDialog(context),
              ),

              const SizedBox(height: 12),

              _menuButton(
                icon: Icons.verified_user,
                label: "Verifikasi Akun",
                color: Colors.green,
                onTap: () => _showVerifyDialog(context),
              ),

              const SizedBox(height: 30),

              // Logout
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // BUTTON COMPONENT
  // =====================================================
  Widget _menuButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DIALOG GANTI EMAIL
  // =====================================================
  void _showChangeEmailDialog(BuildContext context) {
    final emailCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Ganti Email"),
          content: TextField(
            controller: emailCtrl,
            decoration: const InputDecoration(
              hintText: "Masukkan email baru",
              prefixIcon: Icon(Icons.email),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showSuccess(context, "Email berhasil diubah!");
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // DIALOG GANTI PASSWORD
  // =====================================================
  void _showChangePasswordDialog(BuildContext context) {
    final passCtrl = TextEditingController();
    final pass2Ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Ganti Password"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: "Password baru",
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: pass2Ctrl,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: "Ulangi password",
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                if (passCtrl.text != pass2Ctrl.text) {
                  _showError(context, "Password tidak sama!");
                  return;
                }
                Navigator.pop(context);
                _showSuccess(context, "Password berhasil diganti!");
              },
              child: const Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // DIALOG VERIFIKASI AKUN
  // =====================================================
  void _showVerifyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Verifikasi Akun"),
          content: const Text(
            "Kami akan mengirimkan kode verifikasi ke email Anda.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showSuccess(context, "Kode verifikasi telah dikirim!");
              },
              child: const Text("Kirim"),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // POPUP SUKSES & ERROR
  // =====================================================
  void _showSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }
}
