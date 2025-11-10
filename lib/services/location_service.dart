// lib/services/location_service.dart

import 'package:geolocator/geolocator.dart';
import 'dart:async'; // Dibutuhkan untuk Stream dan Timer

class LocationService {
  // Metode untuk memeriksa dan meminta Izin Lokasi
  Future<bool> checkAndRequestPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Tes jika layanan lokasi di perangkat diaktifkan
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Layanan lokasi tidak diaktifkan, beri peringatan kepada user.
      // Di aplikasi nyata, Anda bisa menampilkan dialog.
      print('Lokasi di perangkat tidak aktif.');
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Izin ditolak.
        print('Izin lokasi ditolak oleh pengguna.');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Izin ditolak secara permanen.
      print('Izin lokasi ditolak secara permanen. Tidak bisa meminta izin lagi.');
      return false;
    }
    
    // Izin sudah diberikan
    return true;
  }

  // --- FITUR 1: Merekam Lokasi Saat Ini (Geotagging Real-time) ---
  Future<Position?> getCurrentLocation() async {
    // Pastikan izin sudah ada sebelum mengambil posisi
    if (!await checkAndRequestPermission()) {
      return null;
    }
    
    try {
      // Mengambil lokasi tunggal yang paling akurat
      return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      print('Gagal mendapatkan lokasi saat ini: $e');
      return null;
    }
  }


  // --- FITUR 2: Kalkulasi Lokasi Rata-rata 10 Detik ---
  Future<Position?> getAverageLocation(Duration duration) async {
    if (!await checkAndRequestPermission()) {
      return null;
    }

    List<Position> locations = [];
    final completer = Completer<Position?>();
    
    // Mulai mendengarkan lokasi
    final locationStream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0, // Ambil semua perubahan sekecil apa pun
      ),
    ).listen((Position position) {
      locations.add(position);
      print('Merekam Lokasi ke-${locations.length}: Lat=${position.latitude}, Lon=${position.longitude}');
    });

    // Atur Timer untuk menghentikan perekaman setelah durasi yang ditentukan (misalnya 10 detik)
    Timer(duration, () async {
      // Hentikan Stream
      await locationStream.cancel();
      
      if (locations.isEmpty) {
        completer.complete(null);
        return;
      }
      
      // Kalkulasi Rata-rata
      double totalLat = 0;
      double totalLon = 0;
      
      for (var pos in locations) {
        totalLat += pos.latitude;
        totalLon += pos.longitude;
      }

      double avgLat = totalLat / locations.length;
      double avgLon = totalLon / locations.length;

      // Buat objek Position baru dari rata-rata (simulasi Position objek)
      Position averagePosition = Position(
        latitude: avgLat,
        longitude: avgLon,
        timestamp: DateTime.now(),
        accuracy: 0.0, // Akurasi tidak relevan untuk hasil rata-rata
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0, altitudeAccuracy: 0.0, headingAccuracy: 0.0,
      );
      
      completer.complete(averagePosition);
    });

    // Tunggu sampai timer selesai dan completer diisi
    return completer.future;
  }
}