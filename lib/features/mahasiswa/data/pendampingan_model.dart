enum PendampinganStatus {
  akanDatang,
  berlangsung,
  selesai,
}

class Pendampingan {
  const Pendampingan({
    required this.id,
    required this.mulai,
    required this.selesai,
    required this.lokasi,
    required this.status,
    required this.namaPendamping,
    required this.nimPendamping,
    required this.prodiPendamping,
    required this.whatsappPendamping,
    this.fotoPendamping,
  });

  final String id;
  final DateTime mulai;
  final DateTime selesai;
  final String lokasi;
  final String status;
  final String namaPendamping;
  final String nimPendamping;
  final String prodiPendamping;
  final String whatsappPendamping;
  final String? fotoPendamping;

  PendampinganStatus statusPada([DateTime? waktu]) {
    final now = waktu ?? DateTime.now();

    if (status == 'COMPLETED') {
      return PendampinganStatus.selesai;
    }
    if (status == 'ONGOING') {
      return PendampinganStatus.berlangsung;
    }
    if (now.isBefore(mulai)) {
      return PendampinganStatus.akanDatang;
    }
    if (now.isBefore(selesai)) {
      return PendampinganStatus.berlangsung;
    }
    return PendampinganStatus.selesai;
  }

  String get labelStatus {
    switch (statusPada()) {
      case PendampinganStatus.akanDatang:
        return status == 'PENDING' ? 'Menunggu Konfirmasi' : 'Diterima';
      case PendampinganStatus.berlangsung:
        return 'Berlangsung';
      case PendampinganStatus.selesai:
        return 'Selesai';
    }
  }

  String get rentangJam =>
      '${_formatJam(mulai)} - ${_formatJam(selesai)} WIB';

  String get hariTanggal =>
      '${_namaHari(mulai.weekday)}, ${mulai.day} ${_namaBulan(mulai.month)} ${mulai.year}';

  factory Pendampingan.fromJson(Map<String, dynamic> json) {
    final mentor = json['mentor'] is Map
        ? Map<String, dynamic>.from(json['mentor'])
        : <String, dynamic>{};

    final user = mentor['user'] is Map
        ? Map<String, dynamic>.from(mentor['user'])
        : <String, dynamic>{};

    return Pendampingan(
      id: json['id'].toString(),
      mulai: DateTime.parse(json['startAt'].toString()).toLocal(),
      selesai: DateTime.parse(json['endAt'].toString()).toLocal(),
      lokasi: (json['location'] ?? 'Belum ditentukan').toString(),
      status: (json['status'] ?? 'PENDING').toString(),
      namaPendamping: (user['fullName'] ?? 'Pendamping').toString(),
      nimPendamping: (mentor['studentCode'] ?? '-').toString(),
      prodiPendamping: (mentor['department'] ?? '-').toString(),
      whatsappPendamping: (user['phoneNumber'] ?? '-').toString(),
      fotoPendamping: user['photoUrl']?.toString(),
    );
  }
}

String _formatJam(DateTime waktu) {
  return '${waktu.hour.toString().padLeft(2, '0')}:'
      '${waktu.minute.toString().padLeft(2, '0')}';
}

String _namaHari(int hari) {
  const daftar = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];
  return daftar[hari - 1];
}

String _namaBulan(int bulan) {
  const daftar = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  return daftar[bulan - 1];
}
