
import 'package:flutter/material.dart';

import '../data/jadwal_kegiatan_model.dart';
import '../data/jadwal_kegiatan_store.dart';
import '../widgets/jadwal_kegiatan_empty_state.dart';
import '../widgets/jadwal_kegiatan_jadwal_card.dart';
import '../widgets/jadwal_kegiatan_theme.dart';
import '../widgets/jadwal_kegiatan_tombol.dart';
import '../widgets/jadwal_kegiatan_top_bar.dart';
import 'jadwal_form_page.dart';

/// Halaman Jadwal Kegiatan (aktor Pendamping).
class JadwalKegiatanPage extends StatefulWidget {
  const JadwalKegiatanPage({super.key, this.tampilkanAppBar = true});

  final bool tampilkanAppBar;

  @override
  State<JadwalKegiatanPage> createState() => _JadwalKegiatanPageState();
}

class _JadwalKegiatanPageState extends State<JadwalKegiatanPage> {
  final store = JadwalKegiatanStore.instance;

  @override
  void initState() {
    super.initState();
    _muatJadwal();
  }

  Future<void> _muatJadwal() async {
    try {
      await store.muatJadwal();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat jadwal: $e')));
    }
  }

  Future<void> _bukaForm(BuildContext context) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const JadwalFormPage()));
  }

  Future<void> _konfirmasiHapus(JadwalKegiatan jadwal) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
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
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: JkColors.navy,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Apakah kamu yakin ingin menghapus jadwal '
                '${jadwal.mataKuliah}? '
                'Jadwal yang dihapus tidak dapat dikembalikan.',
                textAlign: TextAlign.center,
                style: JkText.body,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: JkColors.navy,
                side: const BorderSide(color: Color(0xFFD5DCE8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7417),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Ya, Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await store.hapus(jadwal.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal berhasil dihapus')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus jadwal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JkColors.white,
      body: Column(
        children: [
          if (widget.tampilkanAppBar) const JkTopBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(child: Text('Jadwal Kegiatan', style: JkText.h1)),
                const SizedBox(height: 4),
                const Center(
                  child: Text(
                    'Kelola Jadwal kegiatan rutin dan non rutin',
                    style: JkText.body,
                  ),
                ),
                const SizedBox(height: 16),
                JkTombol(
                  kompak: true,
                  label: 'Pengisian Jadwal',
                  icon: Icons.add_box_outlined,
                  onPressed: () => _bukaForm(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<JadwalKegiatan>>(
              valueListenable: store.daftar,
              builder: (context, daftar, _) {
                if (daftar.isEmpty) {
                  return const Center(
                    child: SingleChildScrollView(child: JkEmptyState()),
                  );
                }

                return _DaftarJadwal(
                  daftar: daftar,
                  onHapus: _konfirmasiHapus,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Daftar jadwal dikelompokkan per hari (Senin ... Minggu).
class _DaftarJadwal extends StatelessWidget {
  const _DaftarJadwal({required this.daftar, required this.onHapus});

  final List<JadwalKegiatan> daftar;
  final Future<void> Function(JadwalKegiatan jadwal) onHapus;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    for (final hari in JkFormat.hari) {
      final itemHari = daftar.where((j) => j.hari == hari).toList()
        ..sort((a, b) => a.menitMulai.compareTo(b.menitMulai));

      if (itemHari.isEmpty) continue;

      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10, left: 4),
          child: Text(
            hari,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: JkColors.navy,
            ),
          ),
        ),
      );

      for (final j in itemHari) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: JkJadwalCard(
              jadwal: j,
              onHapus: () => onHapus(j),
            ),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: children,
    );
  }
}
