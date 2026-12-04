import 'package:flutter/material.dart';

import '../core/mhs_colors.dart';
import '../data/jadwal_model.dart';
import '../data/jadwal_store.dart';
import '../widgets/jadwal_cards.dart';
import '../widgets/jadwal_kosong.dart';
import '../widgets/mhs_bars.dart';
import 'jadwal_form_page.dart';

// Biru tab aktif (sama dengan tombol utama di beranda).
const Color _biruAktif = Color(0xFF0057C2);

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key, this.tabAwal = JadwalStatus.akanDatang});

  final JadwalStatus tabAwal;

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  late JadwalStatus _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.tabAwal;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      JadwalStore.instance.muatJadwal();
    });
  }

  Future<void> _tambah() async {
    final hasil = await Navigator.of(context).push<Jadwal>(
      MaterialPageRoute<Jadwal>(builder: (_) => const JadwalFormPage()),
    );

    if (!mounted || hasil == null) return;

    setState(() => _tab = hasil.statusPada(DateTime.now()));

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Jadwal berhasil disimpan')));
  }

  Future<void> _konfirmasiHapus(Jadwal jadwal) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: Color(0xFFFFEFF0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFFF7417),
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Hapus Jadwal?',
              style: TextStyle(
                fontFamily: MhsText.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: MhsColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Apakah kamu yakin ingin menghapus jadwal '
              '${jadwal.mataKuliah}? Jadwal yang dihapus tidak dapat dikembalikan.',
              textAlign: TextAlign.center,
              style: MhsText.body,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7417),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await JadwalStore.instance.hapus(jadwal.id);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Jadwal berhasil dihapus')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus jadwal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = JadwalStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final daftar = store.daftar(_tab);
        final tabKosong = daftar.isEmpty;
        final belumAdaJadwal = store.kosong;

        return Scaffold(
          backgroundColor: MhsColors.white,
          floatingActionButton: belumAdaJadwal
              ? null
              : FloatingActionButton(
                  onPressed: _tambah,
                  tooltip: 'Tambah jadwal',
                  backgroundColor: MhsColors.blue,
                  foregroundColor: MhsColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.add_rounded, size: 30),
                ),
          body: Column(
            children: [
              const MhsSubAppBar(logoDiKanan: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
                  children: [
                    const Text(
                      'Jadwal Pendampingan',
                      textAlign: TextAlign.center,
                      style: MhsText.h2,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kelola sesi pendampingan akademik mahasiswa',
                      textAlign: TextAlign.center,
                      style: MhsText.body,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _TabChip(
                          icon: Icons.edit_calendar_outlined,
                          label:
                              'Akan Datang (${store.jumlah(JadwalStatus.akanDatang)})',
                          aktif: _tab == JadwalStatus.akanDatang,
                          onTap: () =>
                              setState(() => _tab = JadwalStatus.akanDatang),
                        ),
                        const SizedBox(width: 8),
                        _TabChip(
                          icon: Icons.sync_rounded,
                          label:
                              'Berlangsung (${store.jumlah(JadwalStatus.berlangsung)})',
                          aktif: _tab == JadwalStatus.berlangsung,
                          onTap: () =>
                              setState(() => _tab = JadwalStatus.berlangsung),
                        ),
                        const SizedBox(width: 8),
                        _TabChip(
                          icon: Icons.check_circle_outline_rounded,
                          label:
                              'Selesai (${store.jumlah(JadwalStatus.selesai)})',
                          aktif: _tab == JadwalStatus.selesai,
                          onTap: () =>
                              setState(() => _tab = JadwalStatus.selesai),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (tabKosong)
                      JadwalKosongView(
                        onTambah: belumAdaJadwal ? _tambah : null,
                      )
                    else
                      for (final j in daftar)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: JadwalDetailCard(
                            jadwal: j,
                            onHapus: _tab == JadwalStatus.akanDatang
                                ? () => _konfirmasiHapus(j)
                                : null,
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.icon,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? MhsColors.white : MhsColors.navy;
    final radius = BorderRadius.circular(12);

    return Expanded(
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: aktif ? _biruAktif : MhsColors.white,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: aktif
                  ? _biruAktif.withValues(alpha: 0.1)
                  : const Color(0x260F2D5B),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: warna),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: MhsText.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: warna,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
