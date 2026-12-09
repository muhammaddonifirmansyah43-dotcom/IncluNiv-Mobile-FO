import 'package:flutter/material.dart';

import '../../../services/assignment_service.dart';
import 'pendampingan_model.dart';

class PendampinganStore extends ChangeNotifier {
  PendampinganStore._();

  static final PendampinganStore instance = PendampinganStore._();

  final List<Pendampingan> _daftar = [];

  bool sedangMemuat = false;
  String? pesanError;

  List<Pendampingan> get semua => List.unmodifiable(_daftar);

  bool get kosong => _daftar.isEmpty;

  List<Pendampingan> daftar(PendampinganStatus status) {
    final hasil = _daftar
        .where((item) => item.statusPada() == status)
        .toList();

    hasil.sort((a, b) => a.mulai.compareTo(b.mulai));
    return hasil;
  }

  Future<void> muatPenugasan() async {
    sedangMemuat = true;
    pesanError = null;
    notifyListeners();

    try {
      final data = await AssignmentService.getMyAssignments();

      _daftar
        ..clear()
        ..addAll(
          data
              .where((item) => item['status'] != 'CANCELLED')
              .map((item) => Pendampingan.fromJson(item)),
        );
    } catch (e) {
      pesanError = e.toString();
      rethrow;
    } finally {
      sedangMemuat = false;
      notifyListeners();
    }
  }

  void isiDataContoh() {
    final sekarang = DateTime.now();

    _daftar
      ..clear()
      ..addAll([
        Pendampingan(
          id: 'demo-1',
          mulai: sekarang.add(const Duration(days: 1)),
          selesai: sekarang.add(const Duration(days: 1, hours: 2)),
          lokasi: 'Perpustakaan Kampus',
          status: 'ACCEPTED',
          namaPendamping: 'Karina Putri',
          nimPendamping: '2301001',
          prodiPendamping: 'Teknik Informatika',
          whatsappPendamping: '081234567890',
        ),
        Pendampingan(
          id: 'demo-2',
          mulai: sekarang.subtract(const Duration(minutes: 30)),
          selesai: sekarang.add(const Duration(minutes: 90)),
          lokasi: 'Ruang Diskusi A',
          status: 'ONGOING',
          namaPendamping: 'Dina Rahma',
          nimPendamping: '2301002',
          prodiPendamping: 'Sistem Informasi',
          whatsappPendamping: '081234567891',
        ),
        Pendampingan(
          id: 'demo-3',
          mulai: sekarang.subtract(const Duration(days: 2)),
          selesai: sekarang.subtract(const Duration(days: 2)) .add(const Duration(hours: 2)),
          lokasi: 'Ruang Kelas B',
          status: 'COMPLETED',
          namaPendamping: 'Ayu Lestari',
          nimPendamping: '2301003',
          prodiPendamping: 'Pendidikan Luar Biasa',
          whatsappPendamping: '081234567892',
        ),
      ]);

    pesanError = null;
    notifyListeners();
  }

  void kosongkan() {
    _daftar.clear();
    pesanError = null;
    notifyListeners();
  }
}
