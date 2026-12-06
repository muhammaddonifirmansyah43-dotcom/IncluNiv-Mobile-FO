import 'jadwal_dummy.dart';

class AttendanceHistoryItem {
  final String id;
  final int assignmentId;
  final DateTime? confirmedAt;
  final String? notes;
  final JadwalItem jadwal;

  const AttendanceHistoryItem({
    required this.id,
    required this.assignmentId,
    required this.confirmedAt,
    required this.notes,
    required this.jadwal,
  });

  JadwalItem get jadwalItem => jadwal.copyWith(
    status: JadwalStatus.selesai,
    assignmentStatus: 'COMPLETED',
  );

  factory AttendanceHistoryItem.fromJson(Map<String, dynamic> json) {
    final assignment = json['assignment'] is Map
        ? Map<String, dynamic>.from(json['assignment'])
        : <String, dynamic>{};

    if (json['student'] is Map) {
      assignment['student'] = Map<String, dynamic>.from(json['student']);
    }

    return AttendanceHistoryItem(
      id: json['id']?.toString() ?? '',
      assignmentId: int.tryParse(json['assignmentId']?.toString() ?? '') ?? 0,
      confirmedAt: DateTime.tryParse(json['confirmedAt']?.toString() ?? ''),
      notes: json['notes']?.toString(),
      jadwal: JadwalItem.fromJson(assignment),
    );
  }
}
