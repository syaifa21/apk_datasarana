// lib/models/sarana_model.dart

import 'package:flutter/material.dart';

// Nama Kolom di Tabel
class SaranaFields {
  // Tambahkan nama tabel di dalam class ini (Solusi error getter)
  static final String tableName = 'sarana'; 

  static final List<String> values = [
    id,
    namaOdtwa,
    namaSarana,
    lokasiLat,
    lokasiLon,
    kondisi,
    bangunan,
    tahunBangun,
    sumberDana,
    fotoPath,
    fotoLat,
    fotoLon,
    waktuInput,
  ];

  static final String id = '_id'; // ID unik (Primary Key)
  static final String namaOdtwa = 'namaOdtwa';
  static final String namaSarana = 'namaSarana';
  static final String lokasiLat = 'lokasiLat'; 
  static final String lokasiLon = 'lokasiLon'; 
  static final String kondisi = 'kondisi';
  static final String bangunan = 'bangunan';
  static final String tahunBangun = 'tahunBangun';
  static final String sumberDana = 'sumberDana';
  
  static final String fotoPath = 'fotoPath'; 
  static final String fotoLat = 'fotoLat'; 
  static final String fotoLon = 'fotoLon'; 
  static final String waktuInput = 'waktuInput'; 
}

// Class Model utama
class Sarana {
  final int? id;
  final String namaOdtwa;
  final String namaSarana;
  final double lokasiLat;
  final double lokasiLon;
  final String kondisi;
  final String bangunan;
  final int tahunBangun;
  final String sumberDana;
  final String fotoPath;
  final double fotoLat;
  final double fotoLon;
  final DateTime waktuInput;

  const Sarana({
    this.id,
    required this.namaOdtwa,
    required this.namaSarana,
    required this.lokasiLat,
    required this.lokasiLon,
    required this.kondisi,
    required this.bangunan,
    required this.tahunBangun,
    required this.sumberDana,
    required this.fotoPath,
    required this.fotoLat,
    required this.fotoLon,
    required this.waktuInput,
  });
  
  Map<String, Object?> toJson() => {
        SaranaFields.id: id,
        SaranaFields.namaOdtwa: namaOdtwa,
        SaranaFields.namaSarana: namaSarana,
        SaranaFields.lokasiLat: lokasiLat,
        SaranaFields.lokasiLon: lokasiLon,
        SaranaFields.kondisi: kondisi,
        SaranaFields.bangunan: bangunan,
        SaranaFields.tahunBangun: tahunBangun,
        SaranaFields.sumberDana: sumberDana,
        SaranaFields.fotoPath: fotoPath,
        SaranaFields.fotoLat: fotoLat,
        SaranaFields.fotoLon: fotoLon,
        SaranaFields.waktuInput: waktuInput.toIso8601String(),
      };

  static Sarana fromJson(Map<String, Object?> json) => Sarana(
        id: json[SaranaFields.id] as int?,
        namaOdtwa: json[SaranaFields.namaOdtwa] as String,
        namaSarana: json[SaranaFields.namaSarana] as String,
        lokasiLat: json[SaranaFields.lokasiLat] as double,
        lokasiLon: json[SaranaFields.lokasiLon] as double,
        kondisi: json[SaranaFields.kondisi] as String,
        bangunan: json[SaranaFields.bangunan] as String,
        tahunBangun: json[SaranaFields.tahunBangun] as int,
        sumberDana: json[SaranaFields.sumberDana] as String,
        fotoPath: json[SaranaFields.fotoPath] as String,
        fotoLat: json[SaranaFields.fotoLat] as double,
        fotoLon: json[SaranaFields.fotoLon] as double,
        waktuInput: DateTime.parse(json[SaranaFields.waktuInput] as String),
      );
}

extension SaranaCopyWith on Sarana {
  Sarana copyWith({
    int? id,
    String? namaOdtwa,
    String? namaSarana,
    double? lokasiLat,
    double? lokasiLon,
    String? kondisi,
    String? bangunan,
    int? tahunBangun,
    String? sumberDana,
    String? fotoPath,
    double? fotoLat,
    double? fotoLon,
    DateTime? waktuInput,
  }) {
    return Sarana(
      id: id ?? this.id,
      namaOdtwa: namaOdtwa ?? this.namaOdtwa,
      namaSarana: namaSarana ?? this.namaSarana,
      lokasiLat: lokasiLat ?? this.lokasiLat,
      lokasiLon: lokasiLon ?? this.lokasiLon,
      kondisi: kondisi ?? this.kondisi,
      bangunan: bangunan ?? this.bangunan,
      tahunBangun: tahunBangun ?? this.tahunBangun,
      sumberDana: sumberDana ?? this.sumberDana,
      fotoPath: fotoPath ?? this.fotoPath,
      fotoLat: fotoLat ?? this.fotoLat,
      fotoLon: fotoLon ?? this.fotoLon,
      waktuInput: waktuInput ?? this.waktuInput,
    );
  }
}