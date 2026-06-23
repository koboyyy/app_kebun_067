import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'login_page.dart';
import 'profile_page.dart';
import 'maps_kebun_page.dart';
import 'input_kebun_page.dart';
import 'log_aktivitas_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  String role = 'anggota';
  bool isLoading = true;
  int jmlUser = 0;
  int jmlKomentar = 0;
  int jmlVerifikasi = 0;

  @override
  void initState() {
    super.initState();
    ambilRole();
  }

  Future<void> ambilRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final hasilRole = await _firestoreService.getRoleUser();
    muatStatistik();
    if (!mounted) return;

    setState(() {
      role = hasilRole;
      isLoading = false;
    });
  }

  Future<void> muatStatistik() async {
    final userCount = await _firestoreService.getJumlahUser();
    final commentCount = await _firestoreService.getJumlahKomentar();
    final verificationCount = await _firestoreService.getJumlahVerifikasi();

    if (!mounted) return;
    setState(() {
      jmlUser = userCount;
      jmlKomentar = commentCount;
      jmlVerifikasi = verificationCount;
    });
  }

  Future<void> logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String count,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              count,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, color: const Color(0xFF5E4E7A)),
          label: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF5E4E7A),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF5F2F9),
            elevation: 0,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFAF8FD),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Koperasi XYZ',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFFFAF8FD),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.exit_to_app, color: Colors.black87),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFAF8FD),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            // GREEN FOREST ICON
            const Icon(
              Icons.forest,
              size: 110,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            // ROLE LOGIN TEXT
            Text(
              'Role Login: $role',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 24),
            
            // STATISTICS DASHBOARD (CHALLENGE 4)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  _buildStatCard(
                    icon: Icons.people_alt,
                    label: 'User',
                    count: '$jmlUser',
                    color: Colors.blueAccent,
                  ),
                  _buildStatCard(
                    icon: Icons.chat_bubble,
                    label: 'Komentar',
                    count: '$jmlKomentar',
                    color: Colors.orangeAccent,
                  ),
                  _buildStatCard(
                    icon: Icons.verified_user,
                    label: 'Verifikasi',
                    count: '$jmlVerifikasi',
                    color: Colors.greenAccent[700]!,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // MENU BUTTONS DEPENDING ON ROLE
            if (role == 'admin') ...[
              _buildMenuButton(
                icon: Icons.location_on,
                label: 'Input Data Kebun',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InputKebunPage()),
                  );
                },
              ),
              _buildMenuButton(
                icon: Icons.map,
                label: 'Lihat Peta Kebun',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MapsKebunPage()),
                  );
                },
              ),
              _buildMenuButton(
                icon: Icons.person,
                label: 'Profil Pengguna',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
              ),
              _buildMenuButton(
                icon: Icons.history,
                label: 'Log Aktivitas',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LogAktivitasPage()),
                  );
                },
              ),
            ] else ...[
              // For umum/anggota/pengurus roles
              _buildMenuButton(
                icon: Icons.map,
                label: 'Lihat Peta Kebun',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MapsKebunPage()),
                  );
                },
              ),
              _buildMenuButton(
                icon: Icons.person,
                label: 'Profil Pengguna',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

