// lib/pages/home_page.dart

import 'package:flutter/material.dart';
import 'data_entry_page.dart';
import 'detail_page.dart'; 
import '../database_helper.dart';
import '../models/sarana_model.dart';
import '../services/export_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Sarana> saranaList = [];
  bool isLoadingData = false;
  bool isExporting = false;
  
  // Hapus path ikon kustom karena kita kembali ke Material Icons
  // static const String _iconPath = 'lib/assets/icons/'; 

  @override
  void initState() {
    super.initState();
    _refreshSaranaList();
  }

  Future<void> _refreshSaranaList() async {
    setState(() { isLoadingData = true; });
    final data = await DatabaseHelper.instance.readAllSarana();
    setState(() {
      saranaList = data;
      isLoadingData = false;
    });
  }

  void _navigateToAddData() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DataEntryPage()),
    );
    
    if (result == true) {
      _refreshSaranaList();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data berhasil disimpan secara offline!')),
        );
      }
    }
  }
  
  void _navigateToDetail(int saranaId) async {
    final hasChanged = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(saranaId: saranaId),
      ),
    );
    
    if (hasChanged == true) {
      _refreshSaranaList();
    }
  }

  Future<void> _exportData() async {
    setState(() { isExporting = true; });

    final exportService = ExportService();
    final String? message = await exportService.exportSaranaToCsv();
    
    setState(() { isExporting = false; });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message ?? 'Operasi Ekspor Selesai.'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDC - Inventarisasi ODTWA'),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            // ==========================================
            // KEMBALI KE IKON BAWAAN: Icons.download
            // ==========================================
            icon: isExporting 
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.download), // Menggunakan Material Icon
            onPressed: isExporting ? null : _exportData,
            tooltip: 'Ekspor Data ke CSV',
          ),
        ],
      ),
      body: isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : saranaList.isEmpty
              ? const Center(child: Text('Belum ada data inventarisasi tersimpan.\nSilakan input data baru.', textAlign: TextAlign.center,))
              : ListView.builder(
                  itemCount: saranaList.length,
                  itemBuilder: (context, index) {
                    final sarana = saranaList[index];
                    
                    if (sarana.id == null) {
                      return const ListTile(
                        title: Text('Data Rusak (ID null)', style: TextStyle(color: Colors.red)),
                      );
                    }
                    
                    return ListTile(
                      leading: const Icon(Icons.nature_people, color: Colors.green),
                      title: Text(sarana.namaSarana, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        'ODTWA: ${sarana.namaOdtwa} | Kondisi: ${sarana.kondisi}\nLat/Lon: ${sarana.lokasiLat.toStringAsFixed(4)}, ${sarana.lokasiLon.toStringAsFixed(4)}'
                      ),
                      trailing: Text('${sarana.waktuInput.day}/${sarana.waktuInput.month}'),
                      isThreeLine: true,
                      onTap: () => _navigateToDetail(sarana.id!),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddData,
        label: const Text('Input Data Baru'),
        // ==========================================
        // KEMBALI KE IKON BAWAAN: Icons.add_location_alt
        // ==========================================
        icon: const Icon(Icons.add_location_alt), // Menggunakan Material Icon
        backgroundColor: Colors.green,
      ),
    );
  }
}