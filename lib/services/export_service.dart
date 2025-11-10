// lib/services/export_service.dart

import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/sarana_model.dart';
import '../database_helper.dart';

// Fungsi Utilitas untuk Mendapatkan Direktori Utama Ekspor (DIGUNAKAN OLEH DataEntryPage)
Future<String?> getExportDirectoryPath() async {
  try {
    // Menggunakan getExternalStorageDirectory untuk path penyimpanan publik yang aman di Android
    final externalDir = await getExternalStorageDirectory(); 
    if (externalDir == null) {
      return null;
    }
    // Nama folder yang diminta: Export Sarana
    final String dirPath = '${externalDir.path}/Export Sarana'; 
    await Directory(dirPath).create(recursive: true); // Pastikan folder dibuat
    return dirPath;
  } catch (e) {
    return null;
  }
}

class ExportService {

  Future<bool> _requestPermission() async {
    var status = await Permission.storage.request();
    if (status.isDenied) {
      status = await Permission.manageExternalStorage.request();
    }
    return status.isGranted;
  }

  Future<String?> exportSaranaToCsv() async {
    if (!await _requestPermission()) {
      return 'Izin penyimpanan ditolak.';
    }

    final List<Sarana> data = await DatabaseHelper.instance.readAllSarana();
    if (data.isEmpty) {
      return 'Database kosong. Tidak ada data untuk diekspor.';
    }

    List<List<dynamic>> rows = [];
    rows.add(SaranaFields.values.map((e) => e.toUpperCase()).toList());

    for (var sarana in data) {
      rows.add([
        sarana.id, sarana.namaOdtwa, sarana.namaSarana, sarana.lokasiLat, sarana.lokasiLon,
        sarana.kondisi, sarana.bangunan, sarana.tahunBangun, sarana.sumberDana, sarana.fotoPath,
        sarana.fotoLat, sarana.fotoLon, sarana.waktuInput.toIso8601String(),
      ]);
    }

    String csvString = const ListToCsvConverter().convert(rows);

    try {
      // MENGGUNAKAN FUNGSI UTILITAS UNTUK PATH
      final String? dirPath = await getExportDirectoryPath();
      if (dirPath == null) { return 'Gagal mendapatkan folder ekspor.'; }
      
      final fileName = 'PDC_CSV_Export_${DateTime.now().toIso8601String().substring(0, 10)}.csv';
      final String filePath = '$dirPath/$fileName';
      
      final File file = File(filePath);
      await file.writeAsString(csvString);

      return 'Data berhasil diekspor ke $filePath';
      
    } catch (e) {
      return 'Gagal menyimpan file CSV: $e';
    }
  }
}