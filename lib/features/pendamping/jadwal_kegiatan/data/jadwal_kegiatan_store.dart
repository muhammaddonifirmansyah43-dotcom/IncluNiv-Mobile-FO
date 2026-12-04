import 'package:flutter/material.dart';

import 'jadwal_kegiatan_model.dart';
import 'jadwal_kegiatan_service.dart';

/// Penyimpanan jadwal kegiatan pendamping dari backend.
class JadwalKegiatanStore {
  JadwalKegiatanStore._();

  static final JadwalKegiatanStore instance = JadwalKegiatanStore._();

  final ValueNotifier<List<JadwalKegiatan>> daftar =
      ValueNotifier<List<JadwalKegiatan>>([]);

  bool sedangMemuat = false;

  /// Mengambil jadwal kegiatan dari backend.
  Future<void> muatJadwal() async {
    if (sedangMemuat) return;

    sedangMemuat = true;

    try {
      final data = await JadwalKegiatanService.ambilJadwal();

      daftar.value = data.map(_buatDariApi).toList()..sort(_urutkan);
    } finally {
      sedangMemuat = false;
    }
  }

  /// Menyimpan jadwal kegiatan ke backend.
  Future<void> tambah(JadwalKegiatan jadwal) async {
    final indexHari = JkFormat.hari.indexOf(jadwal.hari);

    if (indexHari < 0) {
      throw Exception('Hari jadwal tidak valid');
    }

    // Backend: Minggu = 0, Senin = 1, ..., Sabtu = 6.
    final backendDay = (indexHari + 1) % 7;

    final lokasi = [
      jadwal.gedung.trim(),
      jadwal.ruangan.trim(),
    ].where((bagian) => bagian.isNotEmpty).join(', ');

    final data = await JadwalKegiatanService.tambahJadwal(
      mataKuliah: jadwal.mataKuliah,
      hari: backendDay,
      jamMulai: JkFormat.jam(jadwal.jamMulai),
      jamSelesai: JkFormat.jam(jadwal.jamSelesai),
      lokasi: lokasi.isEmpty ? null : lokasi,
    );

    final hasil = _buatDariApi(data);

    daftar.value = [...daftar.value, hasil]..sort(_urutkan);
  }

  /// Menghapus jadwal kegiatan dari backend.
  Future<void> hapus(String id) async {
    await JadwalKegiatanService.hapusJadwal(id);

    daftar.value = daftar.value.where((jadwal) => jadwal.id != id).toList();
  }

  /// Mengubah data backend menjadi model Flutter.
  JadwalKegiatan _buatDariApi(Map<String, dynamic> data) {
    final backendDay = (data['dayOfWeek'] as num).toInt();

    // Backend: Minggu = 0, sedangkan daftar Flutter dimulai Senin.
    final indexHari = (backendDay + 6) % 7;
    final hari = JkFormat.hari[indexHari];

    final lokasi = (data['location'] ?? '').toString();
    final bagianLokasi = lokasi.split(',');

    return JadwalKegiatan(
      id: data['id'].toString(),
      mataKuliah: (data['courseName'] ?? '').toString(),
      hari: hari,
      jamMulai: _parseWaktu(data['startTime']),
      jamSelesai: _parseWaktu(data['endTime']),
      gedung: bagianLokasi.isNotEmpty ? bagianLokasi.first.trim() : '',
      ruangan: bagianLokasi.length > 1
          ? bagianLokasi.sublist(1).join(',').trim()
          : '',
    );
  }

  TimeOfDay _parseWaktu(dynamic value) {
    final bagian = value.toString().split(':');

    if (bagian.length < 2) {
      throw FormatException('Format waktu tidak valid: $value');
    }

    return TimeOfDay(hour: int.parse(bagian[0]), minute: int.parse(bagian[1]));
  }

  int _urutkan(JadwalKegiatan a, JadwalKegiatan b) {
    final hariA = JkFormat.hari.indexOf(a.hari);
    final hariB = JkFormat.hari.indexOf(b.hari);

    final perHari = hariA.compareTo(hariB);

    if (perHari != 0) return perHari;

    return a.menitMulai.compareTo(b.menitMulai);
  }

  void kosongkan() {
    daftar.value = [];
  }
}
