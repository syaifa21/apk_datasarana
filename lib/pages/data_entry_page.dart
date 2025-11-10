// lib/pages/data_entry_page.dart

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../database_helper.dart'; 
import '../models/photo_data.dart';
import '../models/sarana_model.dart';
import '../services/location_service.dart';
import '../services/export_service.dart';
import 'camera_page.dart';
import 'dart:io'; 

class DataEntryPage extends StatefulWidget {
  final Sarana? sarana; 

  const DataEntryPage({super.key, this.sarana}); 

  @override
  State<DataEntryPage> createState() => _DataEntryPageState();
}

class _DataEntryPageState extends State<DataEntryPage> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _odtwaController = TextEditingController();
  final TextEditingController _saranaController = TextEditingController();
  final TextEditingController _tahunController = TextEditingController();

  final List<String> _kondisiOptions = ['Baik', 'Rusak Ringan', 'Rusak Berat'];
  final List<String> _bangunanOptions = ['Permanen', 'Semi Permanen'];
  final List<String> _danaOptions = ['TNGC', 'Mitra Kelompok', 'Pemda/Pemprov', 'Pihak Lain'];
  
  String? _selectedKondisi;
  String? _selectedBangunan;
  String? _selectedSumberDana;
  
  Position? _avgLocation; 
  PhotoData? _photoData;   

  bool _isLocating = false; 
  bool _isSaving = false;

  // Path Dasar untuk Ikon Kustom
  static const String _iconPath = 'lib/assets/icons/'; // Definisikan path di sini

  @override
  void initState() {
    super.initState();
    if (widget.sarana != null) {
      final sarana = widget.sarana!;
      _odtwaController.text = sarana.namaOdtwa; _saranaController.text = sarana.namaSarana;
      _tahunController.text = sarana.tahunBangun.toString(); _selectedKondisi = sarana.kondisi;
      _selectedBangunan = sarana.bangunan; _selectedSumberDana = sarana.sumberDana;
      
      _avgLocation = Position(latitude: sarana.lokasiLat, longitude: sarana.lokasiLon, 
        timestamp: sarana.waktuInput, accuracy: 0.0, altitude: 0.0, heading: 0.0, speed: 0.0, speedAccuracy: 0.0, altitudeAccuracy: 0.0, headingAccuracy: 0.0,
      );
      _photoData = PhotoData(path: sarana.fotoPath, latitude: sarana.fotoLat, longitude: sarana.fotoLon,
        timestamp: sarana.waktuInput,
      );
    }
  }

  Future<void> _captureAverageLocation() async {
    setState(() { _isLocating = true; _avgLocation = null; });

    final locService = LocationService();
    final Position? position = await locService.getAverageLocation(const Duration(seconds: 10));

    if (!mounted) return; 

    setState(() { _isLocating = false; _avgLocation = position; });

    if (position != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lokasi Rata-rata 10 detik berhasil diambil!')));
    } else {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mendapatkan lokasi. Cek izin GPS.')));
    }
  }

  Future<void> _capturePhoto() async {
    final PhotoData? result = await Navigator.push(context, MaterialPageRoute(builder: (context) => CameraPage())); 
    
    if (!mounted) return;

    if (result != null) {
      setState(() { _photoData = result; });
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto berhasil diambil dan di-geotag!')));
    }
  }


  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate() || _avgLocation == null || _photoData == null) {
      if (_avgLocation == null || _photoData == null) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mohon ambil Lokasi Rata-rata dan Foto terlebih dahulu.')));
      }
      return;
    }
    
    setState(() { _isSaving = true; });
    
    String finalPhotoPath = _photoData!.path;

    try {
      if (widget.sarana == null || !finalPhotoPath.contains('Export Sarana')) { 
          final String? exportDirPath = await getExportDirectoryPath();
          if (exportDirPath == null) {
            throw Exception('Gagal mengakses folder penyimpanan eksternal.');
          }
          
          final String safeName = _odtwaController.text.replaceAll(RegExp(r'[^\w]'), '_') + 
                                  '_' + _saranaController.text.replaceAll(RegExp(r'[^\w]'), '_');
          final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
          final String newFileName = '${safeName}_$timestamp.jpg';
          final String newFilePath = '$exportDirPath/$newFileName';
          
          final File oldFile = File(_photoData!.path);
          final File newFile = await oldFile.copy(newFilePath);
          
          finalPhotoPath = newFile.path;
      }

      final sarana = Sarana(
        id: widget.sarana?.id, namaOdtwa: _odtwaController.text, namaSarana: _saranaController.text, 
        lokasiLat: _avgLocation!.latitude, lokasiLon: _avgLocation!.longitude, kondisi: _selectedKondisi!, 
        bangunan: _selectedBangunan!, tahunBangun: int.parse(_tahunController.text), 
        sumberDana: _selectedSumberDana!, 
        
        fotoPath: finalPhotoPath, 
        fotoLat: _photoData!.latitude, fotoLon: _photoData!.longitude, 
        waktuInput: widget.sarana?.waktuInput ?? DateTime.now(), 
      );

      if (widget.sarana == null) { await DatabaseHelper.instance.create(sarana); } 
      else { await DatabaseHelper.instance.update(sarana); }

      if (mounted) { Navigator.pop(context, true); }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan data atau file: $e')));
      }
    } finally {
      if (mounted) { setState(() { _isSaving = false; }); }
    }
  }

  @override
  void dispose() {
    _odtwaController.dispose();
    _saranaController.dispose();
    _tahunController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.sarana != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Data Sarana' : 'Input Data Sarana Prasarana'), 
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // --- Input Fields (Dihilangkan untuk brevity) ---
              // ... (Input Fields)
              
              const Text('Data Atribut', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              TextFormField(
                controller: _odtwaController, decoration: const InputDecoration(labelText: 'Nama ODTWA'),
                validator: (value) => value!.isEmpty ? 'Nama ODTWA wajib diisi' : null,
              ),
              TextFormField(
                controller: _saranaController, decoration: const InputDecoration(labelText: 'Nama Sarana Prasarana'),
                validator: (value) => value!.isEmpty ? 'Nama Sarana wajib diisi' : null,
              ),
              TextFormField(
                controller: _tahunController, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Tahun Bangun (cth: 2023)'),
                validator: (value) {
                  if (value!.isEmpty || int.tryParse(value) == null || value.length != 4) {
                    return 'Tahun harus 4 digit angka valid';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Kondisi'), value: _selectedKondisi,
                items: _kondisiOptions.map((String val) => DropdownMenuItem<String>(value: val, child: Text(val))).toList(),
                onChanged: (String? newVal) { setState(() => _selectedKondisi = newVal); },
                validator: (value) => value == null ? 'Pilih Kondisi' : null,
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Tipe Bangunan'), value: _selectedBangunan,
                items: _bangunanOptions.map((String val) => DropdownMenuItem<String>(value: val, child: Text(val))).toList(),
                onChanged: (String? newVal) { setState(() => _selectedBangunan = newVal); },
                validator: (value) => value == null ? 'Pilih Tipe Bangunan' : null,
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Sumber Dana'), value: _selectedSumberDana,
                items: _danaOptions.map((String val) => DropdownMenuItem<String>(value: val, child: Text(val))).toList(),
                onChanged: (String? newVal) { setState(() => _selectedSumberDana = newVal); },
                validator: (value) => value == null ? 'Pilih Sumber Dana' : null,
              ),

              const SizedBox(height: 30),
              
              // --- Tombol Lokasi ---
              const Text('Data Spasial & Dokumentasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              
              ElevatedButton.icon(
                onPressed: _isLocating ? null : _captureAverageLocation,
                // ==========================================
                // IKON: LOKASI RATA-RATA (CUSTOM ASSET)
                // ==========================================
                icon: _isLocating 
                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) 
                    : Image.asset(
                        '${_iconPath}gps.png', // Ganti icon_gps.png dengan nama file Anda
                        height: 20, 
                        color: Colors.white, 
                      ),
                label: Text(_isLocating ? 'Merekam Lokasi (10 detik)...' : 'Ambil Lokasi Rata-rata (GPS)'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
              if (_avgLocation != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('Lokasi Terekam: Lat ${_avgLocation!.latitude.toStringAsFixed(6)}, Lon ${_avgLocation!.longitude.toStringAsFixed(6)}',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                ),

              const SizedBox(height: 20),

              // --- Tombol Foto ---
              ElevatedButton.icon(
                onPressed: _capturePhoto,
                // ==========================================
                // IKON: KAMERA (CUSTOM ASSET)
                // ==========================================
                icon: Image.asset(
                  '${_iconPath}camera.png', // Ganti icon_camera.png dengan nama file Anda
                  height: 20, 
                  color: Colors.white, 
                ),
                label: Text(_photoData != null ? 'Foto Terekam (Geotagged)' : 'Ambil Foto Dokumentasi'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: _photoData != null ? Colors.orange : Colors.red, foregroundColor: Colors.white),
              ),
              if (_photoData != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('Foto Geotagged: Lat ${_photoData!.latitude.toStringAsFixed(6)}, Lon ${_photoData!.longitude.toStringAsFixed(6)}',
                      style: const TextStyle(color: Colors.orange)),
                ),
              
              const SizedBox(height: 40),
              
              // --- Tombol Simpan ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveData,
                  // IKON: Simpan (Kembali ke Material Icons)
                  icon: _isSaving ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Icon(Icons.save), 
                  label: Text(_isSaving ? 'Menyimpan...' : (isEditing ? 'Perbarui Data' : 'Simpan Data Offline')), 
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}