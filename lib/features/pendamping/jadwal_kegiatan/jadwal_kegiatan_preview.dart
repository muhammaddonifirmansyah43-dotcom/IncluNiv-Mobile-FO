
// Entry point MANDIRI untuk menguji halaman Jadwal Kegiatan.
// Tidak menyentuh main.dart, routing, atau theme global milik tim.
//
// Jalankan dari root project:
// flutter run -t lib/features/pendamping/jadwal_kegiatan/jadwal_kegiatan_preview.dart
//
// File ini hanya untuk pengujian lokal.

import 'package:flutter/material.dart';

import 'pages/jadwal_kegiatan_page.dart';
import 'widgets/jadwal_kegiatan_theme.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: JkColors.blue),
      ),
      home: const JadwalKegiatanPage(),
    ),
  );
}
