import 'package:flutter/material.dart';

import '../../controller/jadwal_controller.dart';
import '../../data/jadwal_dummy.dart';
import '../../../home/presentation/widgets/home_empty_state.dart';
import '../jadwal_style.dart';
import '../widgets/ajukan_perizinan_dialog.dart';
import '../widgets/jadwal_card.dart';
import '../widgets/jadwal_app_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_tab_bar.dart';
import '../widgets/success_toast.dart';

import '../../../../../services/permission_service.dart';
import '../../../../../services/assignment_service.dart';
import '../../../../../services/attendance_service.dart';
import '../../../../../shared/models/demo_auth_store.dart';

class JadwalPendampinganPage extends StatefulWidget {
  final JadwalStatus initialTab;
  final VoidCallback? onBackTap;

  final void Function(JadwalItem item, String alasan)? onPerizinanSubmitted;

  final bool showAppBar;

  const JadwalPendampinganPage({
    super.key,
    this.initialTab = JadwalStatus.akanDatang,
    this.onBackTap,
    this.onPerizinanSubmitted,
    this.showAppBar = true,
  });

  @override
  State<JadwalPendampinganPage> createState() => _JadwalPendampinganPageState();
}

class _JadwalPendampinganPageState extends State<JadwalPendampinganPage> {
  late final JadwalController _controller;
  bool _isAccepting = false;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();

    _controller = JadwalController(initialTab: widget.initialTab);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
      );
  }

  void _back() {
    if (widget.onBackTap != null) {
      widget.onBackTap!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  // ==========================================
  // PENGAJUAN IZIN
  // ==========================================
  Future<void> _ajukan(JadwalItem item) async {
    final alasan = await AjukanPerizinanDialog.show(context, item);

    if (alasan == null || !mounted) return;

    if (DemoAuthStore.instance.isBackendPendampingLogin) {
      try {
        if (item.startAt == null || item.endAt == null) {
          throw Exception(
            'Waktu penugasan tidak tersedia. '
            'Silakan muat ulang jadwal.',
          );
        }

        final assignmentId = int.tryParse(item.id);

        if (assignmentId == null) {
          throw Exception('ID penugasan tidak valid.');
        }

        await PermissionService.createPermission(
          reason: alasan,
          startAt: item.startAt!,
          endAt: item.endAt!,
          assignmentId: assignmentId,
        );

        if (!mounted) return;

        SuccessToast.show(
          context,
          title: 'Pengajuan Berhasil Dikirim',
          message:
              'Pengajuan izin kamu sedang menunggu '
              'proses persetujuan.',
        );
      } catch (e) {
        if (!mounted) return;

        _snack('Gagal mengajukan izin: $e');
      }

      return;
    }

    _controller.ajukanPerizinan(item.id);

    widget.onPerizinanSubmitted?.call(item, alasan);

    SuccessToast.show(
      context,
      title: 'Pengajuan Berhasil Diproses',
      message:
          'Pengajuan izin kamu telah diproses, '
          'data mahasiswa akan dihapus dari halaman ini',
    );
  }

  // ==========================================
  // PENERIMAAN PENUGASAN
  // ==========================================
  Future<void> _setujui(JadwalItem item) async {
    if (!DemoAuthStore.instance.isBackendPendampingLogin) {
      _snack('Fitur penerimaan membutuhkan akun backend.');
      return;
    }

    final assignmentId = int.tryParse(item.id);

    if (assignmentId == null) {
      _snack('ID penugasan tidak valid.');
      return;
    }

    setState(() => _isAccepting = true);

    try {
      await AssignmentService.acceptAssignment(assignmentId);

      if (!mounted) return;

      await _controller.loadBackendAssignments();

      if (!mounted) return;

      _controller.selectTab(JadwalStatus.berlangsung);

      SuccessToast.show(
        context,
        title: 'Penugasan Berhasil Diterima',
        message: 'Penugasan telah masuk ke tab Berlangsung.',
      );
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal menerima penugasan: $e');
    } finally {
      if (mounted) {
        setState(() => _isAccepting = false);
      }
    }
  }

  // ==========================================
  // KONFIRMASI KEHADIRAN
  // ==========================================
  Future<void> _konfirmasi(JadwalItem item) async {
    if (!DemoAuthStore.instance.isBackendPendampingLogin) {
      _snack('Fitur konfirmasi membutuhkan akun backend.');
      return;
    }

    final assignmentId = int.tryParse(item.id);

    if (assignmentId == null) {
      _snack('ID penugasan tidak valid.');
      return;
    }

    setState(() => _isConfirming = true);

    try {
      await AttendanceService.confirmAttendance(assignmentId);

      if (!mounted) return;

      await _controller.loadBackendAssignments();

      if (!mounted) return;

      _controller.selectTab(JadwalStatus.selesai);

      SuccessToast.show(
        context,
        title: 'Konfirmasi Kehadiran Berhasil',
        message: 'Penugasan telah dipindahkan ke tab Selesai.',
      );
    } catch (e) {
      if (!mounted) return;
      _snack('Gagal mengonfirmasi kehadiran: $e');
    } finally {
      if (mounted) {
        setState(() => _isConfirming = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final items = _controller.visibleItems;

        return Scaffold(
          backgroundColor: JadwalColors.white,
          appBar: widget.showAppBar ? JadwalAppBar(onBack: _back) : null,
          body: SafeArea(
            top: !widget.showAppBar,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                Text(
                  'Jadwal Pendampingan',
                  textAlign: TextAlign.center,
                  style: JadwalText.title,
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Kelola sesi bantuan pendampingan '
                    'akademik mahasiswa',
                    textAlign: TextAlign.center,
                    style: JadwalText.subtitle,
                  ),
                ),
                const SizedBox(height: 20),
                StatusTabBar(
                  selected: _controller.tab,
                  countOf: _controller.count,
                  onChanged: _controller.selectTab,
                ),
                const SizedBox(height: 24),
                if (_controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_controller.loadError != null)
                  Column(
                    children: [
                      const EmptyState(
                        title: 'Gagal Memuat Penugasan',
                        message:
                            'Terjadi kendala saat mengambil data dari server. '
                            'Periksa koneksi internet dan coba kembali.',
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _controller.loadBackendAssignments,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  )
                else if (items.isEmpty)
                  DemoAuthStore.instance.isBackendPendampingLogin
                      ? const EmptyState()
                      : const Padding(
                          padding: EdgeInsets.only(top: 36),
                          child: HomeEmptyState(),
                        )
                else
                  for (final item in items) ...[
                    JadwalCard(
                      key: ValueKey(item.id),
                      item: item,
                      onAjukanPerizinan: () => _ajukan(item),
                      onSetujui: _isAccepting ? null : () => _setujui(item),
                      onKonfirmasi: _isConfirming
                          ? null
                          : () => _konfirmasi(item),
                    ),
                    const SizedBox(height: 20),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}
