// lib/pages/camera_page.dart

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import '../models/photo_data.dart';
import '../services/location_service.dart';
// Hapus import: import 'package:flutter/services.dart';

class CameraPage extends StatefulWidget {
  CameraPage({super.key}); 

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isCameraReady = false;

  @override
  void initState() {
    super.initState();
    // PENTING: HAPUS SEMUA KODE SystemChrome.setPreferredOrientations() di sini
    _initializeCamera();
  }

  // 1. Inisialisasi Kamera
  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();

      if (_cameras.isNotEmpty) {
        _controller = CameraController(
          _cameras.first, 
          ResolutionPreset.high, 
          enableAudio: false,
          // Ini memastikan orientasi kamera saat ini dipasang
          imageFormatGroup: ImageFormatGroup.jpeg, 
        );

        await _controller!.initialize();
        if (mounted) {
          setState(() {
            _isCameraReady = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error Kamera: $e')),
        );
        Navigator.pop(context);
      }
    }
  }

  // 2. Fungsi Ambil Foto dan Geotagging
  Future<void> _takePictureAndGeotag() async {
    if (!_isCameraReady || _controller == null || _controller!.value.isTakingPicture) {
      return;
    }

    try {
      final LocationService locService = LocationService();
      Position? currentPosition = await locService.getCurrentLocation();

      if (currentPosition == null) {
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Gagal mendapatkan lokasi GPS. Coba lagi.')),
            );
        }
        return;
      }
      
      // Ambil Foto: Paket camera sudah otomatis berusaha memperbaiki orientasi Exif.
      final XFile file = await _controller!.takePicture();

      final PhotoData result = PhotoData(
        path: file.path,
        latitude: currentPosition.latitude,
        longitude: currentPosition.longitude,
        timestamp: DateTime.now(),
      );

      if (mounted) {
        Navigator.pop(context, result);
      }

    } catch (e) {
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil foto: $e')),
        );
       }
    }
  }

  @override
  void dispose() {
    // PENTING: HAPUS SEMUA KODE SystemChrome.setPreferredOrientations() di sini
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraReady) {
      return Scaffold( 
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56.0),
          child: AppBar(title: const Text('Kamera (PDC)'),),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    // Hitung Rasio Aspek Pratinjau
    // Untuk memastikan pratinjau mengisi layar dengan orientasi yang benar.
    final size = MediaQuery.of(context).size;
    final scale = size.aspectRatio * _controller!.value.aspectRatio;

    return Scaffold(
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56.0),
          child: AppBar(title: const Text('Kamera (PDC)'),),
      ),
      body: Center(
        child: Transform.scale(
          scale: scale,
          // Posisikan pratinjau kamera di tengah, meskipun dimensinya berubah
          alignment: Alignment.topCenter,
          child: CameraPreview(_controller!),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _takePictureAndGeotag,
        child: const Icon(Icons.camera_alt),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}