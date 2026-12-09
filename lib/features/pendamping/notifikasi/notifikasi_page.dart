
import 'package:flutter/material.dart';

import '../../../core/api/token_storage.dart';
import '../../../models/notification_model.dart';
import '../../../services/notification_service.dart';
import '../../../shared/models/demo_auth_store.dart';

// ======================================================
// MODEL TAMPILAN - DIPAKAI UI ASLI DAN DATA BACKEND
// ======================================================

class NotifikasiItem {
  final int id;
  final String judul;
  final String pesan;
  final String waktu;
  final String? type;
  final int? referenceId;
  final bool dummy;
  bool sudahDibaca;

  NotifikasiItem({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.waktu,
    this.type,
    this.referenceId,
    this.dummy = false,
    this.sudahDibaca = false,
  });

  factory NotifikasiItem.fromApi(NotificationModel model) {
    final date = model.createdAt.toLocal();

    String two(int value) => value.toString().padLeft(2, '0');

    final waktu =
        '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';

    return NotifikasiItem(
      id: model.id,
      judul: model.title,
      pesan: model.body,
      waktu: waktu,
      type: model.type,
      referenceId: model.referenceId,
      sudahDibaca: model.isRead,
    );
  }
}

// ======================================================
// HALAMAN NOTIFIKASI ASLI INCLUNIV
// ======================================================

class NotifikasiPage extends StatefulWidget {
  // false = data Backend sungguhan
  // true = dummy untuk preview
  final bool demoMode;

  // Callback membuka Jadwal Pendampingan.
  final VoidCallback? onOpenAssignment;

  const NotifikasiPage({
    super.key,
    this.demoMode = false,
    this.onOpenAssignment,
  });

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  static const Color navy = Color(0xFF0F2D5B);
  static const Color blue = Color(0xFF3B82F6);
  static const Color orange = Color(0xFFF97316);
  static const Color lightBlue = Color(0xFFE6F0FF);

  final NotificationService _service = NotificationService();

  final List<NotifikasiItem> _notifikasi = [];
  final Set<int> _updatingIds = {};

  String? _token;
  String? _error;

  bool _loading = true;
  bool _loadingMore = false;

  int _page = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();

    if (widget.demoMode) {
      _loadDummy();
    } else {
      _loadNotifications();
    }
  }

  // ====================================================
  // DUMMY ASLI - TIDAK DIHAPUS
  // ====================================================

  void _loadDummy() {
    _notifikasi.clear();

    final isNewAccount =
        DemoAuthStore.instance.isNewPendampingLogin;

    if (!isNewAccount) {
      _notifikasi.addAll([
        NotifikasiItem(
          id: 1,
          judul: 'Pendampingan Baru',
          pesan:
              'Kamu mendapatkan tugas pendampingan untuk Carmenita',
          waktu: '08.00',
          type: 'ASSIGNMENT_CREATED',
          dummy: true,
        ),
        NotifikasiItem(
          id: 2,
          judul: 'Pendampingan Baru',
          pesan:
              'Kamu mendapatkan tugas pendampingan untuk Koenho',
          waktu: '08.00',
          type: 'ASSIGNMENT_CREATED',
          dummy: true,
        ),
        NotifikasiItem(
          id: 3,
          judul: 'Pendampingan Baru',
          pesan:
              'Kamu mendapatkan tugas pendampingan untuk Carmen',
          waktu: '07.00',
          type: 'ASSIGNMENT_CREATED',
          dummy: true,
          sudahDibaca: true,
        ),
        NotifikasiItem(
          id: 4,
          judul: 'Pendampingan Baru',
          pesan:
              'Kamu mendapatkan tugas pendampingan untuk Jamelin',
          waktu: '07.00',
          type: 'ASSIGNMENT_CREATED',
          dummy: true,
          sudahDibaca: true,
        ),
        NotifikasiItem(
          id: 5,
          judul: 'Pendampingan Baru',
          pesan:
              'Kamu mendapatkan tugas pendampingan untuk Kak Ia',
          waktu: '07.00',
          type: 'ASSIGNMENT_CREATED',
          dummy: true,
          sudahDibaca: true,
        ),
      ]);
    }

    _loading = false;
  }

  // ====================================================
  // GET NOTIFIKASI DARI BACKEND
  // ====================================================

  Future<void> _loadNotifications() async {
    if (widget.demoMode) {
      setState(_loadDummy);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await TokenStorage.getToken();

      if (token == null || token.trim().isEmpty) {
        throw Exception('Silakan login kembali.');
      }

      final result = await _service.getNotifications(
        token: token,
        page: 1,
        limit: 20,
      );

      if (!mounted) return;

      setState(() {
        _token = token;
        _notifikasi
          ..clear()
          ..addAll(
            result.items.map(NotifikasiItem.fromApi),
          );

        _page = result.page;
        _totalPages = result.totalPages;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  // ====================================================
  // PAGINATION - MUAT NOTIFIKASI BERIKUTNYA
  // ====================================================

  Future<void> _loadMore() async {
    if (
      widget.demoMode ||
      _loadingMore ||
      _page >= _totalPages
    ) {
      return;
    }

    final token = _token;
    if (token == null) return;

    setState(() {
      _loadingMore = true;
    });

    try {
      final result = await _service.getNotifications(
        token: token,
        page: _page + 1,
        limit: 20,
      );

      if (!mounted) return;

      final existingIds =
          _notifikasi.map((item) => item.id).toSet();

      setState(() {
        _notifikasi.addAll(
          result.items
              .where(
                (item) => !existingIds.contains(item.id),
              )
              .map(NotifikasiItem.fromApi),
        );

        _page = result.page;
        _totalPages = result.totalPages;
      });
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Gagal memuat notifikasi tambahan: $error',
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingMore = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ====================================================
  // PATCH SUDAH DIBACA / BELUM DIBACA
  // ====================================================

  Future<bool> _setRead(
    NotifikasiItem item,
    bool read,
  ) async {
    if (_updatingIds.contains(item.id)) {
      return false;
    }

    if (item.sudahDibaca == read) {
      return true;
    }

    // Mode dummy hanya mengubah state lokal.
    if (widget.demoMode && item.dummy) {
      setState(() {
        item.sudahDibaca = read;
      });

      return true;
    }

    final token = _token;

    if (token == null || token.isEmpty) {
      _showMessage('Silakan login kembali.');
      return false;
    }

    setState(() {
      _updatingIds.add(item.id);
    });

    try {
      final updated = read
          ? await _service.markAsRead(
              token: token,
              notificationId: item.id,
            )
          : await _service.markAsUnread(
              token: token,
              notificationId: item.id,
            );

      if (!mounted) return false;

      setState(() {
        final index = _notifikasi.indexWhere(
          (element) => element.id == updated.id,
        );

        if (index != -1) {
          _notifikasi[index] =
              NotifikasiItem.fromApi(updated);
        }
      });

      return true;
    } catch (error) {
      _showMessage(
        'Gagal memperbarui notifikasi: $error',
      );

      return false;
    } finally {
      if (mounted) {
        setState(() {
          _updatingIds.remove(item.id);
        });
      }
    }
  }

  // ====================================================
  // AKSI KLIK KARTU NOTIFIKASI
  // ====================================================

  Future<void> _openNotification(NotifikasiItem item) async {
    if (_updatingIds.contains(item.id)) return;

    if (!item.sudahDibaca) {
      final success = await _setRead(item, true);

      if (!success) return;
    }

    if (!mounted) return;

    // Data dummy tidak membuka penugasan sungguhan.
    if (widget.demoMode) return;

    if (item.type == 'ASSIGNMENT_CREATED') {
      widget.onOpenAssignment?.call();
    }
  }

  // ====================================================
  // EMPTY STATE ASLI
  // ====================================================

  Widget _emptyNotifikasi() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 30,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: lightBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: Color(0xFFF36E0F),
                size: 65,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Belum Ada Notifikasi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Belum ada notifikasi untuk saat ini. '
              'Notifikasi akan muncul ketika kamu '
              'mendapatkan penugasan pendampingan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ====================================================
  // HALAMAN NOTIFIKASI - TAMPILAN ASLI
  // ====================================================

  @override
  Widget build(BuildContext context) {
    final belumDibaca = _notifikasi
        .where((item) => !item.sudahDibaca)
        .toList();

    final telahDibaca = _notifikasi
        .where((item) => item.sudahDibaca)
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFEDF1FF),
        foregroundColor: navy,
        elevation: 1,
        shadowColor: Colors.black26,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 25),
          tooltip: 'Kembali',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Color(0xFF17243B),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (!widget.demoMode)
            IconButton(
              tooltip: 'Refresh notifikasi',
              onPressed:
                  _loading ? null : _loadNotifications,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _loadNotifications,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                : _notifikasi.isEmpty
                    ? _emptyNotifikasi()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          18, 14, 18, 24,
                        ),
                        children: [
                          _judulBagian('Belum dibaca'),
                          const SizedBox(height: 10),
                          if (belumDibaca.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 20,
                              ),
                              child: Center(
                                child: Text(
                                  'Tidak ada notifikasi yang belum dibaca',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ...belumDibaca.map(
                            _kartuNotifikasi,
                          ),
                          const SizedBox(height: 16),
                          _judulBagian('Telah dibaca'),
                          const SizedBox(height: 10),
                          if (telahDibaca.isEmpty)
                            const Center(
                              child: Text(
                                'Belum ada notifikasi yang dibaca',
                              ),
                            ),
                          ...telahDibaca.map(
                            _kartuNotifikasi,
                          ),
                          if (!widget.demoMode &&
                              _page < _totalPages)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 16,
                              ),
                              child: ElevatedButton(
                                onPressed: _loadingMore
                                    ? null
                                    : _loadMore,
                                child: Text(
                                  _loadingMore
                                      ? 'Memuat...'
                                      : 'Muat Lebih Banyak',
                                ),
                              ),
                            ),
                        ],
                      ),
      ),
    );
  }

  // ====================================================
  // JUDUL BAGIAN ASLI
  // ====================================================

  Widget _judulBagian(String judul) {
    return Text(
      judul,
      style: const TextStyle(
        color: navy,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // ====================================================
  // KARTU NOTIFIKASI ASLI - TERHUBUNG API
  // ====================================================

  Widget _kartuNotifikasi(NotifikasiItem item) {
    final bool dibaca = item.sudahDibaca;
    final bool sedangUpdate =
        _updatingIds.contains(item.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: dibaca ? Colors.white : lightBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: dibaca
              ? const Color(0xFFE1E1E1)
              : const Color(0xFFD9E6F9),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 4,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: sedangUpdate
            ? null
            : () => _openNotification(item),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                14,
                18,
                40,
                12,
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor:
                        dibaca ? orange : blue,
                    child: const Icon(
                      Icons.person,
                      size: 37,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.judul,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B2235),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.pesan,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF273247),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            item.waktu,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF929292),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // TOMBOL SUDAH DIBACA / BELUM DIBACA
            Positioned(
              right: 5,
              top: 5,
              child: IconButton(
                tooltip: dibaca
                    ? 'Tandai sebagai belum dibaca'
                    : 'Tandai sebagai telah dibaca',
                constraints: const BoxConstraints(
                  minWidth: 36,
                  minHeight: 36,
                ),
                padding: EdgeInsets.zero,
                onPressed: sedangUpdate
                    ? null
                    : () => _setRead(item, !dibaca),
                icon: sedangUpdate
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        dibaca
                            ? Icons.mark_email_unread_outlined
                            : Icons.check_circle,
                        color: const Color(0xFF1565C0),
                        size: 21,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
