import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  final Function(Map<String, dynamic>) onResult;
  const HomePage({super.key, required this.onResult});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  final _classCtrl = TextEditingController();

  bool loading = false;
  String resultText = "";
  Color resultColor = Colors.transparent;

  final Map<String, String> questions = {
    "q1": "Saya pernah dipukul, didorong, atau ditendang oleh teman.",
    "q2": "Barang milik saya pernah dirusak oleh teman.",
    "q3": "Barang saya pernah diambil tanpa izin oleh teman.",
    "q4": "Saya pernah diejek atau dihina oleh teman.",
    "q5": "Saya pernah dipanggil dengan nama yang tidak saya sukai.",
    "q6": "Saya pernah dijadikan bahan lelucon oleh teman di depan orang lain.",
    "q7": "Saya pernah dikucilkan dari kelompok teman sebaya.",
    "q8": "Saya pernah tidak diajak bermain atau belajar bersama teman.",
    "q9": "Saya merasa teman-teman sengaja menjauh dari saya.",
    "q10": "Saya pernah dijauhi setelah gosip buruk tentang saya disebarkan.",
    "q11": "Saya merasa tidak memiliki teman dekat karena dijauhi.",
    "q12": "Saya sering merasa tidak diterima di lingkungan sekolah.",
    "q13": "Saya sering dibiarkan sendirian ketika kegiatan kelompok berlangsung.",
    "q14": "Saya merasa takut pergi ke sekolah karena ada teman yang mengganggu.",
    "q15": "Saya merasa sedih atau cemas karena perlakuan teman.",
    "q16": "Saya sering menerima pesan atau komentar jahat di media sosial.",
    "q17": "Saya pernah difitnah atau dijelek-jelekkan lewat internet.",
    "q18": "Saya pernah diejek di media sosial oleh teman sekolah.",
  };

  Map<String, int> answers = {for (int i = 1; i <= 18; i++) "q$i": 1};

  Future<void> submit() async {
    if (_nameCtrl.text.isEmpty || _classCtrl.text.isEmpty) {
      setState(() {
        resultText = "⚠️ Harap isi semua data siswa sebelum mengirim.";
        resultColor = Colors.amber.shade200.withOpacity(0.9);
      });
      return;
    }

    setState(() {
      loading = true;
      resultText = "";
    });

    final url = Uri.parse("http://localhost:8000/submit");

    final payload = {
      "student_name": _nameCtrl.text,
      "student_id": _idCtrl.text,
      "class_name": _classCtrl.text,
      "answers": answers.entries
          .map((e) => {"question_id": e.key, "answer": e.value})
          .toList(),
    };

    try {
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        widget.onResult(body);

        setState(() {
          resultText = "✅ Data berhasil dikirim! Silakan buka tab Hasil.";
          resultColor = Colors.green.shade200.withOpacity(0.9);
        });

        // ============================
        // 📌 POPUP SETELAH KIRIM DATA
        // ============================
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                "Butuh Bantuan?",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: const Text(
                "Hubungi nomor ini jika butuh bantuan lebih lanjut:\n\n📞 0812-3456-7890",
                style: TextStyle(fontSize: 15),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Tutup"),
                ),
              ],
            );
          },
        );
      } else {
        setState(() {
          resultText = "❌ Gagal mengirim data (${res.statusCode})";
          resultColor = Colors.red.shade200.withOpacity(0.9);
        });
      }
    } catch (e) {
      setState(() {
        resultText = "⚠️ Tidak dapat terhubung ke server.\n$e";
        resultColor = Colors.red.shade200.withOpacity(0.9);
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Widget buildQuestion(String id) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            questions[id]!,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Color(0xFF0D1B2A),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [1, 2, 3, 4].map((value) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text("$value"),
                    selected: answers[id] == value,
                    selectedColor: const Color(0xFF0D1B2A),
                    backgroundColor: const Color(0xFF415A77),
                    labelStyle: TextStyle(
                      color: answers[id] == value
                          ? Colors.white
                          : Colors.white70,
                    ),
                    onSelected: (_) => setState(() => answers[id] = value),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("1: Tidak Pernah", style: TextStyle(fontSize: 12)),
              Text("4: Sangat Sering", style: TextStyle(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D1B2A), Color(0xFF1B263B), Color(0xFF415A77)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            children: [
              const SizedBox(height: 30),

              // Card Input Data Siswa
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _nameCtrl,
                      label: "Nama Lengkap",
                      icon: Icons.person,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _idCtrl,
                      label: "NIS / ID Siswa",
                      icon: Icons.badge,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _classCtrl,
                      label: "Kelas",
                      icon: Icons.school,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ExpansionTile(
                title: const Text(
                  "📝 Isi Kuesioner (1–4)",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                iconColor: Colors.white,
                collapsedIconColor: Colors.white70,
                children: [
                  ...questions.keys.map(buildQuestion).toList(),
                  const SizedBox(height: 10),
                ],
              ),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: loading ? null : submit,
                icon: const Icon(Icons.send_rounded),
                label: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Kirim Jawaban"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                  padding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: resultColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  resultText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0D1B2A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white),
        filled: true,
        fillColor: Colors.white.withOpacity(0.15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white, width: 1.2),
        ),
      ),
    );
  }
}
