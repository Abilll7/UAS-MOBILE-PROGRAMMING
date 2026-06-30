import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import 'profile_screen.dart';
import 'today_page.dart';
import 'history_page.dart';
import '../widgets/transaction_form.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  // Membuat state untuk menyimpan tab bawah yang sedang aktif.
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Mengganti halaman utama berdasarkan menu bawah yang dipilih.
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  // Memuat profil user aktif, lalu menampilkan halaman Hari Ini atau Riwayat.
  Widget build(BuildContext context) {
    final currentUser = AuthService.currentUser;
    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: AuthService.userProfileStream(currentUser.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data?.data();
        if (data == null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Profil user tidak ditemukan.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: AuthService.signOut,
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final user = AppUser.fromMap(uid: currentUser.uid, data: data);
        final pages = <Widget>[
          TodayPage(
            user: user,
            onProfileTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileScreen(user: user),
                ),
              );
            },
          ),
          const HistoryPage(),
        ];

        return Scaffold(
          body: pages.elementAt(_selectedIndex),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final saved = await showTransactionFormSheet(context);
              if (saved == true && mounted) {
                setState(() => _selectedIndex = 0);
              }
            },
            tooltip: 'Tambah Data',
            backgroundColor: Colors.blue,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, color: Colors.white),
          ),
          bottomNavigationBar: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  Expanded(
                    child: _buildNavItem(
                      icon: Icons.today,
                      label: 'Hari Ini',
                      index: 0,
                    ),
                  ),
                  const SizedBox(width: 72),
                  Expanded(
                    child: _buildNavItem(
                      icon: Icons.history,
                      label: 'Riwayat',
                      index: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Membuat item navigasi bawah dan memberi warna berbeda saat aktif.
  Widget _buildNavItem({required IconData icon, required String label, required int index}) {
    final bool isActive = _selectedIndex == index;
    final Color color = isActive ? Colors.red : Colors.grey;

    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
