// lib/widgets/transaction_form.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Membuka bottom sheet untuk menambah atau mengedit transaksi, lalu menyimpan hasilnya ke Firestore.
Future<bool?> showTransactionFormSheet(BuildContext context, {DocumentSnapshot? document}) {
  final rootContext = context;
  Map<String, dynamic>? existingData = document?.data() as Map<String, dynamic>?;

  final TextEditingController descriptionController = TextEditingController(text: existingData?['description']);
  final TextEditingController amountController = TextEditingController(text: existingData?['amount']?.toString());

  const Map<String, List<String>> categoriesByType = {
    'PENJUALAN': ['Liquid', 'Device', 'Aksesoris'],
    'PENGELUARAN': ['Perlengkapan', 'Tagihan', 'Pemeliharaan', 'Administrasi'],
  };

  String transactionType = existingData?['type'] ?? 'PENJUALAN';
  final bool isEditing = document != null;
  if (!categoriesByType.containsKey(transactionType)) {
    transactionType = 'PENJUALAN';
  }

  String? selectedCategory;

  if (existingData != null) {
    String existingCategory = existingData['category'];
    if (categoriesByType[transactionType]!.contains(existingCategory)) {
      selectedCategory = existingCategory;
    }
  }

  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(document == null ? 'Tambah Transaksi Baru' : 'Edit Transaksi', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  if (isEditing)
                    Chip(
                      avatar: Icon(
                        transactionType == 'PENJUALAN' ? Icons.arrow_upward : Icons.arrow_downward,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        transactionType == 'PENJUALAN' ? 'Penjualan' : 'Pengeluaran',
                      ),
                      labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      backgroundColor: transactionType == 'PENJUALAN' ? Colors.green : Colors.red,
                    )
                  else
                    ToggleButtons(
                      isSelected: [transactionType == 'PENJUALAN', transactionType == 'PENGELUARAN'],
                      onPressed: (index) => setModalState(() {
                        transactionType = index == 0 ? 'PENJUALAN' : 'PENGELUARAN';
                        if (!categoriesByType[transactionType]!.contains(selectedCategory)) {
                          selectedCategory = null;
                        }
                      }),
                      borderRadius: BorderRadius.circular(8),
                      selectedColor: Colors.white,
                      fillColor: transactionType == 'PENJUALAN' ? Colors.green : Colors.red,
                      children: const [Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Penjualan')), Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Pengeluaran'))],
                    ),
                  const SizedBox(height: 16),
                  TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Deskripsi')),
                  TextField(controller: amountController, decoration: const InputDecoration(labelText: 'Jumlah'), keyboardType: TextInputType.number),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    hint: const Text('Pilih Kategori'),
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: categoriesByType[transactionType]!.map((String category) => DropdownMenuItem<String>(value: category, child: Text(category))).toList(),
                    onChanged: (String? newValue) {
                      setModalState(() {
                        selectedCategory = newValue;
                      });
                    },
                    validator: (value) => value == null ? 'Kategori tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Simpan'),
                      onPressed: () async {
                        final String description = descriptionController.text;
                        final double? amount = double.tryParse(amountController.text);
                        String finalCategory = selectedCategory ?? '';

                        if (description.isNotEmpty && amount != null && finalCategory.isNotEmpty) {
                          final transactionData = {'description': description, 'amount': amount, 'type': transactionType, 'category': finalCategory, 'timestamp': Timestamp.now()};
                          if (document == null) {
                            await FirebaseFirestore.instance.collection('transactions').add(transactionData);
                          } else {
                            await document.reference.update(transactionData);
                          }
                          if (context.mounted) {
                            Navigator.pop(context, true);
                          }
                          if (rootContext.mounted) {
                            ScaffoldMessenger.of(rootContext).showSnackBar(const SnackBar(content: Text('Transaksi berhasil disimpan!')));
                          }
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
