
import 'package:flutter/material.dart';

/// Helper format khusus modul Jadwal Kegiatan.
class JkFormat {
  JkFormat._();

  static const List<String> hari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Contoh: 07:00
  static String jam(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Model jadwal kegiatan pendamping.
class JadwalKegiatan {
  const JadwalKegiatan({
    required this.id,
    required this.mataKuliah,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.gedung,
    required this.ruangan,
  });

  final String id;
  final String mataKuliah;
  final String hari;
  final TimeOfDay jamMulai;
  final TimeOfDay jamSelesai;
  final String gedung;
  final String ruangan;

  int get menitMulai => jamMulai.hour * 60 + jamMulai.minute;

  String get waktuLabel =>
      '${JkFormat.jam(jamMulai)} - ${JkFormat.jam(jamSelesai)}';

  String get hariTanggalLabel => hari;
}
