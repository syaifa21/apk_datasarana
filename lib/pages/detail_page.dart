// lib/pages/detail_page.dart

import 'package:flutter/material.dart';
import 'dart:io';
import '../database_helper.dart';
import '../models/sarana_model.dart';
import 'data_entry_page.dart'; // Untuk navigasi ke Edit

class DetailPage extends StatefulWidget {
  final int saranaId; // Menerima ID item yang akan ditampilkan

  const DetailPage({super.key, required this.saranaId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Sarana> _futureSarana;

  @override
  void initState() {
    super.initState();
    _futureSarana = DatabaseHelper.instance.readSarana(widget.saranaId);
  }
  
  // Fungsi untuk Menghapus Data
  Future<void> _deleteSarana(int id) async {
    await DatabaseHelper.instance.delete(id);
    if (mounted) {
      // Kembali ke HomePage dan beri tahu bahwa ada perubahan
      Navigator.pop(context, true); 
    }
  }

  // Fungsi untuk Navigasi ke Halaman Edit (Update)
  void _navigateToEdit(Sarana sarana) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DataEntryPage(sarana: sarana)), // Kirim objek Sarana untuk diedit
    );
    
    if (result == true) {
      // Jika berhasil diedit, muat ulang data di halaman ini
      setState(() {
        _futureSarana = DatabaseHelper.instance.readSarana(widget.saranaId);
      });
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data berhasil diperbarui!')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Sarana>(
      future: _futureSarana,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        } else if (snapshot.hasError) {
          return Scaffold(appBar: AppBar(title: const Text('Detail Error')), body: Center(child: Text('Error: ${snapshot.error}')));
        } else if (!snapshot.hasData) {
          return Scaffold(appBar: AppBar(title: const Text('Detail Kosong')), body: const Center(child: Text('Data tidak ditemukan.')));
        }

        final sarana = snapshot.data!;
        return Scaffold(
          appBar: AppBar(
            title: Text(sarana.namaSarana),
            backgroundColor: Colors.green,
            actions: [
              // Tombol EDIT
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _navigateToEdit(sarana),
                tooltip: 'Edit Data',
              ),
              // Tombol DELETE
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => showDialog( // Konfirmasi sebelum hapus
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Konfirmasi Hapus'),
                    content: const Text('Apakah Anda yakin ingin menghapus data sarana ini?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _deleteSarana(sarana.id!);
                        },
                        child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ),
                tooltip: 'Hapus Data',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Foto Dokumentasi
                const Text('FOTO DOKUMENTASI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(),
                if (sarana.fotoPath.isNotEmpty) 
                  Image.file(
                    File(sarana.fotoPath),
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const SizedBox(
                      height: 250, child: Center(child: Text('Foto tidak ditemukan (path rusak).')),
                    ),
                  ) 
                else 
                  const Text('Tidak ada foto terekam.'),
                const SizedBox(height: 20),

                // Detail Atribut
                const Text('DATA ATRIBUT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(),
                _buildInfoRow('ODTWA', sarana.namaOdtwa),
                _buildInfoRow('Sarana', sarana.namaSarana),
                _buildInfoRow('Kondisi', sarana.kondisi, sarana.kondisi == 'Baik' ? Colors.green : Colors.red),
                _buildInfoRow('Bangunan', sarana.bangunan),
                _buildInfoRow('Tahun Bangun', sarana.tahunBangun.toString()),
                _buildInfoRow('Sumber Dana', sarana.sumberDana),
                _buildInfoRow('Waktu Input', sarana.waktuInput.toString().substring(0, 16)),
                
                const SizedBox(height: 20),

                // Detail Spasial
                const Text('DATA SPASIAL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(),
                _buildInfoRow('Lokasi Rata-rata (Lat/Lon)', '${sarana.lokasiLat.toStringAsFixed(6)}, ${sarana.lokasiLon.toStringAsFixed(6)}'),
                _buildInfoRow('Geotag Foto (Lat/Lon)', '${sarana.fotoLat.toStringAsFixed(6)}, ${sarana.fotoLon.toStringAsFixed(6)}'),
                _buildInfoRow('Path File Foto', sarana.fotoPath, Colors.grey),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildInfoRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 3, child: Text(value, style: TextStyle(color: valueColor))),
        ],
      ),
    );
  }
}