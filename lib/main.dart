// lib/main.dart

import 'package:flutter/material.dart';
import 'pages/home_page.dart'; // Nanti kita buat file ini

void main() {
  // Pastikan binding Flutter sudah diinisialisasi
  WidgetsFlutterBinding.ensureInitialized();
  
  // Catatan: Jika ingin menggunakan kamera langsung di sini,
  // harus menginisialisasi list kamera, tapi kita lakukan di CameraPage saja.
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Sarana',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const HomePage(), // Arahkan ke halaman utama
    );
  }
}