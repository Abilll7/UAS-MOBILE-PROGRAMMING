// lib/screens/today_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../widgets/transaction_form.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({
    super.key,
    required this.user,
    required this.onProfileTap,
  });

  final AppUser user;
  final VoidCallback onProfileTap;

  @override
  // Membuat state untuk memuat dan mengelola transaksi hari ini.
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  final Map<String, IconData> categoryIcons = {
    'Liquid': Icons.water_drop_outlined,
    'Device': Icons.devices_other_outlined,
    'Aksesoris': Icons.cable_outlined,
    'Perlengkapan': Icons.inventory_2_outlined,
    'Tagihan': Icons.receipt_long_outlined,
    'Pemeliharaan': Icons.build_circle_outlined,
    'Administrasi': Icons.admin_panel_settings_outlined,
  };

  @override
  // Membangun halaman hari ini, termasuk ringkasan kas dan daftar transaksi terbaru.
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    DateTime startOfDay = DateTime(now.year, now.month, now.day);
    DateTime endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final Stream<QuerySnapshot> transactionsStream = FirebaseFirestore.instance
        .collection('transactions')
        .where('timestamp', isGreaterThanOrEqualTo: startOfDay)
        .where('timestamp', isLessThanOrEqualTo: endOfDay)
        .orderBy('timestamp', descending: true)
        .snapshots();
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        toolbarHeight: 96,
        titleSpacing: 16,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hallo, ${widget.user.vaporistaName}',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.user.branch,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: widget.onProfileTap,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: Colors.indigo.shade100,
                child: Icon(
                  Icons.person,
                  color: Colors.indigo.shade700,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.grey[100],
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===================================================================
          // KARTU RINGKASAN DENGAN DESAIN BARU
          // ===================================================================
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: Container(
              width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.shade800,
                        Colors.deepPurple.shade700,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 6,
                        right: -8,
                        child: _buildDotCluster(
                          rows: 5,
                          columns: 6,
                          dotColor: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      Positioned(
                        bottom: -6,
                        left: -4,
                        child: _buildDotCluster(
                          rows: 4,
                          columns: 5,
                          dotColor: Colors.cyanAccent.withValues(alpha: 0.18),
                        ),
                      ),
                      Column(
                        children: [
                          StreamBuilder<QuerySnapshot>(
                            stream: transactionsStream,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: SizedBox(
                                    height: 28,
                                    width: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                              }

                              double dailySales = 0, dailyExpense = 0;
                              for (var doc in snapshot.data!.docs) {
                                var data = doc.data() as Map<String, dynamic>;
                                if (data['type'] == 'PENJUALAN') {
                                  dailySales += (data['amount'] as num);
                                } else {
                                  dailyExpense += (data['amount'] as num);
                                }
                              }
                              double dailyBalance = dailySales - dailyExpense;

                              return Column(
                                children: [
                                  Text(
                                    'Total Uang Kas Hari ini',
                                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                                  ),
                                  Text(
                                    currencyFormatter.format(dailyBalance),
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Divider(
                                    height: 32,
                                    thickness: 0.8,
                                    color: Colors.white.withValues(alpha: 0.18),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildDailyActivityColumn(
                                        icon: Icons.arrow_circle_up_rounded,
                                        label: 'Penjualan Harian',
                                        amount: dailySales,
                                        color: Colors.greenAccent,
                                        formatter: currencyFormatter,
                                      ),
                                      _buildDailyActivityColumn(
                                        icon: Icons.arrow_circle_down_rounded,
                                        label: 'Pengeluaran Harian',
                                        amount: dailyExpense,
                                        color: Colors.redAccent,
                                        formatter: currencyFormatter,
                                        isRightAligned: true,
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text('Detail Transaksi Hari Ini', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),

          // --- DAFTAR TRANSAKSI HARI INI ---
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: transactionsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Belum ada transaksi hari ini.'));
                }
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: snapshot.data!.docs.map((DocumentSnapshot document) {
                    Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
                    bool isPengeluaran = data['type'] == 'PENGELUARAN';
                    IconData icon = categoryIcons[data['category']] ?? Icons.more_horiz_outlined;
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                      child: ListTile(
                        contentPadding: const EdgeInsets.only(left: 12, right: 4),
                        minLeadingWidth: 32,
                        onTap: () async {
                          final saved = await showTransactionFormSheet(context, document: document);
                          if (saved == true && mounted) {
                            setState(() {});
                          }
                        },
                        leading: Icon(icon, color: Colors.grey[600], size: 30),
                        title: Text(
                          data['description'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            data['category'] ?? '-',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currencyFormatter.format(data['amount']),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isPengeluaran ? Colors.red : Colors.green,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              onPressed: () => _confirmDeleteTransaction(
                                document: document,
                                description: data['description'] ?? 'Transaksi',
                              ),
                              icon: const Icon(Icons.delete_outline),
                              color: Colors.redAccent,
                              iconSize: 20,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Hapus',
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget helper baru untuk kolom aktivitas harian
  // Membuat kolom ringkasan untuk penjualan atau pengeluaran harian.
  Widget _buildDailyActivityColumn({required IconData icon, required String label, required double amount, required Color color, required NumberFormat formatter, bool isRightAligned = false}) {
    return Column(
      crossAxisAlignment: isRightAligned ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
        const SizedBox(height: 4),
        Text(formatter.format(amount), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
      ],
    );
  }

  // Membuat dekorasi titik pada kartu ringkasan agar tampilannya lebih hidup.
  Widget _buildDotCluster({
    required int rows,
    required int columns,
    required Color dotColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        rows,
        (_) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              columns,
              (_) => Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Menampilkan dialog konfirmasi, lalu menghapus transaksi dari Firestore jika disetujui.
  Future<void> _confirmDeleteTransaction({
    required DocumentSnapshot document,
    required String description,
  }) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Transaksi'),
          content: Text('Yakin ingin menghapus "$description"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Tidak'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await document.reference.delete();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$description dihapus')),
      );
    }
  }
}
