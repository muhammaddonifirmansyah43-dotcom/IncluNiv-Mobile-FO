import 'package:flutter/material.dart';

import '../../pendamping/jadwal_kegiatan/widgets/jadwal_kegiatan_tombol.dart';

import '../core/format_waktu.dart';
import '../core/mhs_colors.dart';
import '../data/jadwal_model.dart';
import '../data/jadwal_store.dart';
import '../widgets/jadwal_kosong.dart';
import '../widgets/mhs_bars.dart';
import 'jadwal_form_page.dart';

const Color _navy = Color(0xFF0F2D5B);
const Color _biruMuda = Color(0xFFF0F3FF);
const Color _border = Color(0xFFD9E2F2);
const Color _oranye = Color(0xFFFF7417);

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key, this.tabAwal = JadwalStatus.akanDatang});

  final JadwalStatus tabAwal;

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final store = JadwalStore.instance;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      store.muatJadwal();
    });
  }

  Future<void> _tambah() async {
    final hasil = await Navigator.of(context).push<Jadwal>(
      MaterialPageRoute<Jadwal>(builder: (_) => const JadwalFormPage()),
    );

    if (!mounted || hasil == null) return;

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
                color: _oranye,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Hapus Jadwal?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: MhsText.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: MhsColors.navy,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Apakah kamu yakin ingin menghapus jadwal '
              '${jadwal.mataKuliah}? '
              'Jadwal yang dihapus tidak dapat dikembalikan.',
              textAlign: TextAlign.center,
              style: MhsText.body,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: _navy,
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
              backgroundColor: _oranye,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await store.hapus(jadwal.id);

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
    return Scaffold(
      backgroundColor: MhsColors.white,
      body: Column(
        children: [
          const MhsSubAppBar(logoDiKanan: true),
          Expanded(
            child: AnimatedBuilder(
              animation: store,
              builder: (context, _) {
                final daftar = [
                  ...store.daftar(JadwalStatus.berlangsung),
                  ...store.daftar(JadwalStatus.akanDatang),
                ];

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                  children: [
                    const Text(
                      'Jadwal Kegiatan',
                      textAlign: TextAlign.center,
                      style: MhsText.h2,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Kelola jadwal kegiatan perkuliahan rutin',
                      textAlign: TextAlign.center,
                      style: MhsText.body,
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: JkTombol(
                        label: 'Pengisian Jadwal',
                        icon: Icons.add_box_outlined,
                        kompak: true,
                        onPressed: _tambah,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (store.sedangMemuat && daftar.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 70),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (daftar.isEmpty)
                      const JadwalKosongView(
                        pesan:
                            'Belum ada jadwal perkuliahan. '
                            'Silakan pilih Pengisian Jadwal untuk '
                            'menambahkan jadwal kuliah rutin.',
                      )
                    else
                      for (final hari in daftarHari) ...[
                        if (daftar.any((j) => j.hari == hari)) ...[
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 8,
                              bottom: 10,
                              left: 4,
                            ),
                            child: Text(
                              hari,
                              style: const TextStyle(
                                fontFamily: MhsText.fontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                          ),
                          for (final jadwal in daftar.where(
                            (j) => j.hari == hari,
                          ))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _KartuJadwal(
                                jadwal: jadwal,
                                onHapus: () => _konfirmasiHapus(jadwal),
                              ),
                            ),
                        ],
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuJadwal extends StatelessWidget {
  const _KartuJadwal({required this.jadwal, required this.onHapus});

  final Jadwal jadwal;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _biruMuda,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0F2D5B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
            child: Row(
              children: [
                const Icon(Icons.menu_book_outlined, size: 22, color: _navy),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    jadwal.mataKuliah,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: MhsText.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A0F2D5B),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _BarisDetail(label: 'Hari', nilai: jadwal.hari),
                const SizedBox(height: 8),
                _BarisDetail(label: 'Waktu', nilai: jadwal.rentangJam),
                if (jadwal.gedung.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _BarisDetail(label: 'Gedung / Lokasi', nilai: jadwal.gedung),
                ],
                if (jadwal.ruangan.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _BarisDetail(label: 'Ruang', nilai: jadwal.ruangan),
                ],
                if (jadwal.dosen != null &&
                    jadwal.dosen!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _BarisDetail(label: 'Dosen', nilai: jadwal.dosen!),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Align(
       alignment: Alignment.centerRight,
       child: TextButton.icon(
         onPressed: onHapus,
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: _oranye,
              ),
              label: const Text('Hapus Jadwal'),
              style: TextButton.styleFrom(
                foregroundColor: _oranye,
                textStyle: const TextStyle(
                  fontFamily: MhsText.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarisDetail extends StatelessWidget {
  const _BarisDetail({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    const gaya = TextStyle(
      fontFamily: MhsText.fontFamily,
      fontSize: 12,
      color: _navy,
      height: 1.3,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(label, style: gaya.copyWith(fontWeight: FontWeight.w800)),
        ),
        const Text(':  ', style: gaya),
        Expanded(child: Text(nilai, style: gaya)),
      ],
    );
  }
}

