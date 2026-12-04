
import 'package:flutter/material.dart';

import '../core/format_waktu.dart';

enum JadwalStatus { akanDatang, berlangsung, selesai }

class Pendamping {
  const Pendamping({
    required this.nama,
    required this.nim,
    required this.prodi,
    required this.whatsapp,
  });

  final String nama;
  final String nim;
  final String prodi;
  final String whatsapp;

  String get inisial {
    final bagian = nama.trim().split(RegExp(r'\s+'));
    if (bagian.isEmpty) return '';
    return bagian.length == 1
        ? bagian.first.substring(0, 1).toUpperCase()
        : '${bagian.first[0]}${bagian[1][0]}'.toUpperCase();
  }

  static const Pendamping contoh = Pendamping(
    nama: 'Dimas Arya Pratama',
    nim: '225150201111045',
    prodi: "FILKOM • S1 Teknik Informatika '22",
    whatsapp: '0812-980-7654',
  );
}

class Jadwal {
  const Jadwal({
    required this.id,
    required this.mataKuliah,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.gedung,
    required this.ruangan,
    required this.pendamping,
    this.dosen,
  });

  final String id;
  final String mataKuliah;
  final String hari;
  final TimeOfDay jamMulai;
  final TimeOfDay jamSelesai;
  final String gedung;
  final String ruangan;
  final String? dosen;
  final Pendamping pendamping;

  String get lokasi =>
      ruangan.isEmpty ? gedung : '$gedung, $ruangan';

  String get rentangJam =>
      '${formatJam(jamMulai)} - ${formatJam(jamSelesai)} WIB';

  DateTime _tanggalDenganJam(DateTime tanggal, TimeOfDay jam) {
    return DateTime(
      tanggal.year,
      tanggal.month,
      tanggal.day,
      jam.hour,
      jam.minute,
    );
  }

  bool sedangBerlangsungPada(DateTime now) {
    final hariIni = daftarHari[now.weekday - 1];

    if (hari != hariIni) return false;

    final mulaiHariIni = _tanggalDenganJam(now, jamMulai);
    final selesaiHariIni = _tanggalDenganJam(now, jamSelesai);

    return !now.isBefore(mulaiHariIni) &&
        now.isBefore(selesaiHariIni);
  }

  /// Menghitung tanggal pertemuan berikutnya dari hari dan jam rutin.
  DateTime pertemuanBerikutnya([DateTime? waktuSekarang]) {
    final now = waktuSekarang ?? DateTime.now();
    final indexHari = daftarHari.indexOf(hari);

    if (indexHari == -1) {
      throw Exception('Hari jadwal tidak valid');
    }

    final targetWeekday = indexHari + 1;
    var selisihHari = (targetWeekday - now.weekday + 7) % 7;

    var tanggal = DateTime(
      now.year,
      now.month,
      now.day + selisihHari,
    );

    final calonMulai = _tanggalDenganJam(tanggal, jamMulai);

    if (!calonMulai.isAfter(now)) {
      selisihHari += 7;
      tanggal = DateTime(
        now.year,
        now.month,
        now.day + selisihHari,
      );
    }

    return tanggal;
  }

  JadwalStatus statusPada(DateTime now) {
    if (sedangBerlangsungPada(now)) {
      return JadwalStatus.berlangsung;
    }

    return JadwalStatus.akanDatang;
  }
}
