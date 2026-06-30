import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  // Membangun halaman profil user dan tombol logout.
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.grey[100],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            CircleAvatar(
              radius: 48,
              backgroundColor: Colors.indigo.shade100,
              child: Icon(
                Icons.person,
                size: 52,
                color: Colors.indigo.shade700,
              ),
            ),
            const SizedBox(height: 24),
            _ProfileTile(label: 'Nama Vaporista', value: user.vaporistaName),
            _ProfileTile(label: 'Cabang', value: user.branch),
            _ProfileTile(label: 'Username', value: user.username),
            const Spacer(),
            FilledButton.icon(
              onPressed: () async {
                await AuthService.signOut();
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  // Membuat satu kartu informasi profil, misalnya nama, cabang, atau username.
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(label),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
