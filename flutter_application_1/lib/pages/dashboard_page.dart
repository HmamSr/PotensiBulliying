import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Map<String, double> dataKategori = {
    "Rendah": 0,
    "Sedang": 0,
    "Tinggi": 0,
  };

  bool isLoading = true;
  final String apiDashboardUrl = "http://127.0.0.1:8000/dashboard";

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      final response = await http.get(Uri.parse(apiDashboardUrl));
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        setState(() {
          dataKategori = {
            "Rendah": (result["Rendah"] ?? 0).toDouble(),
            "Sedang": (result["Sedang"] ?? 0).toDouble(),
            "Tinggi": (result["Tinggi"] ?? 0).toDouble(),
          };
          isLoading = false;
        });
      } else {
        throw Exception("Gagal ambil data: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error ambil data dashboard: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Color getCategoryColor(String kategori) {
    switch (kategori) {
      case "Rendah":
        return const Color(0xFF4CAF50);
      case "Sedang":
        return const Color(0xFFFFC107);
      case "Tinggi":
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = dataKategori.values.reduce((a, b) => a + b);
    final isEmpty = total == 0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0D1B2A),
              Color(0xFF1B263B),
              Color(0xFF415A77),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 100),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "📊 Distribusi Potensi Bullying",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 40),
                    if (isEmpty)
                      const Text(
                        "Belum ada data yang tersedia.",
                        style: TextStyle(color: Colors.white70),
                      )
                    else
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 260,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 80,
                                  borderData: FlBorderData(show: false),
                                  sections: dataKategori.entries.map((entry) {
                                    final persen = (entry.value / total) * 100;
                                    return PieChartSectionData(
                                      color: getCategoryColor(entry.key),
                                      value: entry.value,
                                      radius: 80,
                                      title: "${persen.toStringAsFixed(1)}%",
                                      titleStyle: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    );
                                  }).toList(),
                                ),
                                swapAnimationDuration:
                                    const Duration(milliseconds: 900),
                                swapAnimationCurve: Curves.easeOutCubic,
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.people_alt_rounded,
                                    size: 36, color: Colors.white),
                                const SizedBox(height: 6),
                                Text(
                                  "${total.toInt()} siswa",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 50),
                    Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: dataKategori.keys.map((kategori) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                          child: Chip(
                            backgroundColor: Colors.white.withOpacity(0.9),
                            avatar: CircleAvatar(
                              backgroundColor: getCategoryColor(kategori),
                            ),
                            label: Text(
                              kategori,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
