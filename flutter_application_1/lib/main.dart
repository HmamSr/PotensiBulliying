  import 'package:flutter/material.dart';
  import 'models/user_model.dart';
  import 'pages/login_page.dart';
  import 'pages/home_page.dart';
  import 'pages/about_page.dart';
  import 'pages/result_page.dart';
  import 'pages/dashboard_page.dart';
  import 'pages/profile_page.dart';

  void main() {
    runApp(const MyApp());
  }

  class MyApp extends StatelessWidget {
    const MyApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        title: 'Deteksi Bullying',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color(0xFFEAF0F7),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0D1B2A),
            primary: const Color(0xFF0D1B2A),
            secondary: const Color(0xFF415A77),
          ),
          useMaterial3: true,
          fontFamily: 'Poppins',
        ),
        home: const LoginPage(),
      );
    }
  }

  class MainPage extends StatefulWidget {
    final UserModel user;
    const MainPage({super.key, required this.user});

    @override
    State<MainPage> createState() => _MainPageState();
  }

  class _MainPageState extends State<MainPage> with SingleTickerProviderStateMixin {
    int _selectedIndex = 0;
    Map<String, dynamic>? resultData;

    void updateResult(Map<String, dynamic> data) {
      setState(() {
        resultData = data;
        _selectedIndex = 1;
      });
    }

    @override
    Widget build(BuildContext context) {
      final bool isAdmin = widget.user.role == 'admin';

      final List<Widget> pages = isAdmin
          ? [
              ResultPage(result: resultData ?? {}),
              const DashboardPage(),
              const AboutPage(),
            ]
          : [
              HomePage(onResult: updateResult),
              const AboutPage(),
            ];

      final List<NavigationDestination> destinations = isAdmin
          ? const [
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Hasil',
              ),
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.info_outline),
                selectedIcon: Icon(Icons.info),
                label: 'Tentang',
              ),
            ]
          : const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.info_outline),
                selectedIcon: Icon(Icons.info),
                label: 'Tentang',
              ),
            ];

      return Scaffold(
        extendBody: true,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1B2A).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shield_rounded, color: Color(0xFF0D1B2A)),
              ),
              const SizedBox(width: 10),
              Text(
                'Deteksi Bullying',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: Color(0xFF0D1B2A),
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(user: widget.user),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(2, 2),
                      ),
                      const BoxShadow(
                        color: Colors.white,
                        blurRadius: 4,
                        offset: Offset(-2, -2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.person, color: Color(0xFF0D1B2A)),
                ),
              ),
            ),
          ],
        ),

        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: pages[_selectedIndex],
        ),

        // 🌙 Modern Navigation Bar (Glass Effect)
        bottomNavigationBar: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: Colors.transparent,
                indicatorColor: const Color(0xFF0D1B2A).withOpacity(0.15),
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF0D1B2A),
                    );
                  }
                  return const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: Color(0xFF778DA9),
                  );
                }),
              ),
              child: NavigationBar(
                height: 65,
                selectedIndex: _selectedIndex,
                animationDuration: const Duration(milliseconds: 400),
                onDestinationSelected: (index) {
                  setState(() => _selectedIndex = index);
                },
                labelBehavior:
                    NavigationDestinationLabelBehavior.onlyShowSelected,
                destinations: destinations,
              ),
            ),
          ),
        ),
      );
    }
  }
