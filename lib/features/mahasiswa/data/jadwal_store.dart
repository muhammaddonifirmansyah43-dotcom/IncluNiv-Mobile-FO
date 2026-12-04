
import 'package:flutter/material.dart';

import '../core/format_waktu.dart';
import 'jadwal_model.dart';
import 'jadwal_service.dart';

/// Penyimpanan jadwal yang terhubung dengan backend.
class JadwalStore extends ChangeNotifier {
  JadwalStore._();

  static final JadwalStore instance = JadwalStore._();

  final List<Jadwal> _items = [];

  bool _sedangMemuat = false;

  bool get kosong => _items.isEmpty;
  bool get sedangMemuat => _sedangMemuat;

  List<Jadwal> daftar(JadwalStatus status) {
    final now = DateTime.now();

    final hasil = _items
        .where((j) => j.statusPada(now) == status)
        .toList()
      ..sort((a, b) {
        return a
            .pertemuanBerikutnya(now)
            .compareTo(b.pertemuanBerikutnya(now));
      });

    return status == JadwalStatus.selesai
        ? hasil.reversed.toList()
        : hasil;
  }

  int jumlah(JadwalStatus status) => daftar(status).length;

  /// Mengambil jadwal mahasiswa dari backend.
  Future<void> muatJadwal() async {
    if (_sedangMemuat) return;

    _sedangMemuat = true;
    notifyListeners();

    try {
      final data = await JadwalService.ambilJadwal();

      _items
        ..clear()
        ..addAll(data.map(_buatDariApi));
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Menyimpan jadwal rutin baru ke backend.
  Future<Jadwal> tambah(Jadwal jadwal) async {
    final indexHari = daftarHari.indexOf(jadwal.hari);

    if (indexHari == -1) {
      throw Exception('Hari jadwal tidak valid');
    }

    // Flutter: Senin=0, Minggu=6.
    // Backend: Minggu=0, Senin=1.
    final backendDay = (indexHari + 1) % 7;

    final lokasi = [
      jadwal.gedung,
      jadwal.ruangan,
    ].where((bagian) => bagian.trim().isNotEmpty).join(', ');

    final data = await JadwalService.tambahJadwal(
      mataKuliah: jadwal.mataKuliah,
      hari: backendDay,
      jamMulai: _formatWaktu(jadwal.jamMulai),
      jamSelesai: _formatWaktu(jadwal.jamSelesai),
      lokasi: lokasi.isEmpty ? null : lokasi,
    );

    final hasil = _buatDariApi(data);

    _items.add(hasil);
    notifyListeners();

    return hasil;
  }

  /// Menghapus jadwal mahasiswa dari backend dan daftar lokal.
  Future<void> hapus(String id) async {
    await JadwalService.hapusJadwal(id);

    _items.removeWhere((jadwal) => jadwal.id == id);
    notifyListeners();
  }

  /// Mengubah respons backend menjadi objek Jadwal.
  Jadwal _buatDariApi(Map<String, dynamic> data) {
    final backendDay = (data['dayOfWeek'] as num).toInt();

    if (backendDay < 0 || backendDay > 6) {
      throw Exception('Hari jadwal dari server tidak valid');
    }

    final hari = daftarHari[backendDay == 0 ? 6 : backendDay - 1];
    final jamMulai = _parseWaktu(data['startTime']);
    final jamSelesai = _parseWaktu(data['endTime']);

    final lokasi = (data['location'] ?? '').toString();

    return Jadwal(
      id: data['id'].toString(),
      mataKuliah: (data['courseName'] ?? '').toString(),
      hari: hari,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      gedung: lokasi,
      ruangan: '',
      pendamping: Pendamping.contoh,
    );
  }

  TimeOfDay _parseWaktu(dynamic value) {
    final bagian = value.toString().split(':');

    if (bagian.length < 2) {
      throw Exception('Format waktu dari server tidak valid');
    }

    return TimeOfDay(
      hour: int.parse(bagian[0]),
      minute: int.parse(bagian[1]),
    );
  }

  String _formatWaktu(TimeOfDay waktu) {
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return '$jam:$menit';
  }

  /// Data dummy khusus akun demo dan preview.
  void isiDataContoh() {
    final now = DateTime.now();
    _items.clear();

    _items.add(
      _contoh(
        'Pancasila',
        now.subtract(const Duration(minutes: 30)),
        const Duration(hours: 2),
      ),
    );

    const akan = [
      'Interaksi Manusia & Komputer',
      'Desain UI UX',
      'Pemrograman Web',
      'Agama Islam',
    ];

    for (var i = 0; i < akan.length; i++) {
      _items.add(
        _contoh(
          akan[i],
          now.add(Duration(days: i + 1)),
          const Duration(hours: 2),
        ),
      );
    }

    notifyListeners();
  }

  Jadwal _contoh(String mk, DateTime start, Duration durasi) {
    final end = start.add(durasi);

    return Jadwal(
      id: '${mk.hashCode}-${start.microsecondsSinceEpoch}',
      mataKuliah: mk,
      hari: namaHari(start),
      jamMulai: TimeOfDay(hour: start.hour, minute: start.minute),
      jamSelesai: TimeOfDay(hour: end.hour, minute: end.minute),
      gedung: 'Gedung F FILKOM',
      ruangan: 'Ruang 3.2',
      dosen: 'Dr. Eng. Herman Tolle, S.T., M.T.',
      pendamping: Pendamping.contoh,
    );
  }

  /// Mengosongkan jadwal lokal.
  void kosongkan() {
    _items.clear();
    notifyListeners();
  }
}
