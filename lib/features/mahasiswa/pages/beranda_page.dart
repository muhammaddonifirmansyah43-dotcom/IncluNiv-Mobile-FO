
import 'package:flutter/material.dart';

import '../core/mhs_colors.dart';
import '../data/jadwal_model.dart';
import '../data/jadwal_store.dart';
import '../data/profil_store.dart';
import '../widgets/jadwal_cards.dart';
import '../widgets/jadwal_kosong.dart';
import '../widgets/mhs_bars.dart';
import '../widgets/mhs_button.dart';
import '../widgets/stat_card.dart';
import 'jadwal_page.dart';
import 'profil_page.dart';

/// Beranda mahasiswa difabel. Hanya konten halaman (tanpa sidebar/navigasi global).
class BerandaMahasiswaPage extends StatelessWidget {
  const BerandaMahasiswaPage({super.key});

  static const Color _biruTombol = Color(0xFF0057C2);

  void _bukaProfil(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProfilMahasiswaPage()),
    );
  }

  void _bukaJadwal(
    BuildContext context, [
    JadwalStatus tab = JadwalStatus.akanDatang,
  ]) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => JadwalPage(tabAwal: tab)));
  }

  Future<void> _konfirmasiHapus(BuildContext context, Jadwal jadwal) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEFF0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFFF7417),
                  size: 54,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Hapus Jadwal?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF17345F),
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Apakah Anda yakin ingin menghapus jadwal '
                '${jadwal.mataKuliah} ini? '
                'Data yang dihapus tidak dapat dikembalikan.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF71829D),
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(dialogContext, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 58),
                        side: const BorderSide(
                          color: Color(0xFFDCE4EF),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          color: Color(0xFF4B5C75),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          Navigator.pop(dialogContext, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7417),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(0, 58),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Ya, Hapus',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (konfirmasi != true || !context.mounted) return;

    try {
      await JadwalStore.instance.hapus(jadwal.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal berhasil dihapus')),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus jadwal: $error')),
      );
    }
  }

  Widget _judul(String teks) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(teks, style: MhsText.section),
  );

  @override
  Widget build(BuildContext context) {
    final jadwalStore = JadwalStore.instance;
    final profil = ProfilStore.instance;

    return Scaffold(
      backgroundColor: MhsColors.white,
      body: AnimatedBuilder(
        animation: Listenable.merge([jadwalStore, profil]),
        builder: (context, _) {
          final kosong = jadwalStore.kosong;
          final berlangsung = jadwalStore.daftar(JadwalStatus.berlangsung);
          final akanDatang = jadwalStore.daftar(JadwalStatus.akanDatang);
          final selesai = jadwalStore.jumlah(JadwalStatus.selesai);

          String angka(int n) => kosong ? '—' : '$n';

          return Column(
            children: [
              MhsBrandBar(onProfilTap: () => _bukaProfil(context)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${profil.panggilan}',
                        style: MhsText.h1.copyWith(fontSize: 26),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Universitas Brawijaya berkomitmen memberikan '
                        'kesetaraan hak belajar melalui Pusat Layanan '
                        'Disabilitas (PLD).',
                        style: MhsText.body,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: MhsStatCard(
                              icon: Icons.event_note_rounded,
                              iconBackground: MhsColors.lightBlue,
                              iconColor: MhsColors.blue,
                              value: angka(akanDatang.length),
                              label: 'Akan Datang',
                              background: MhsColors.white,
                              valueColor: MhsColors.navy,
                              labelColor: MhsColors.navy,
                              onTap: () => _bukaJadwal(context),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MhsStatCard(
                              icon: Icons.play_arrow_rounded,
                              iconBackground: MhsColors.orange,
                              iconColor: MhsColors.white,
                              value: angka(berlangsung.length),
                              label: 'Berlangsung',
                              background: MhsColors.white,
                              valueColor: MhsColors.orange,
                              labelColor: MhsColors.orange,
                              orangeDot: true,
                              onTap: () => _bukaJadwal(
                                context,
                                JadwalStatus.berlangsung,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MhsStatCard(
                              icon: Icons.check_rounded,
                              iconBackground: const Color(0x33FFFFFF),
                              iconColor: MhsColors.white,
                              value: angka(selesai),
                              label: 'Selesai',
                              background: MhsColors.navy,
                              valueColor: MhsColors.white,
                              labelColor: MhsColors.white,
                              onTap: () =>
                                  _bukaJadwal(context, JadwalStatus.selesai),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      MhsButton(
                        label: 'Jadwal Perkuliahan',
                        icon: Icons.event_note_rounded,
                        background: _biruTombol,
                        onPressed: () => _bukaJadwal(context),
                      ),
                      if (berlangsung.isEmpty && akanDatang.isEmpty)
                        Center(
                          child: JadwalKosongView(
                            pesan: kosong
                                ? null
                                : 'Tidak ada pendampingan yang sedang '
                                    'berlangsung atau akan datang.',
                          ),
                        )
                      else ...[
                        if (berlangsung.isNotEmpty) ...[
                          _judul('Pendampingan Sedang Berlangsung'),
                          for (final j in berlangsung)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: JadwalRingkasCard(
                                jadwal: j,
                                onLihatDetail: () => _bukaJadwal(
                                  context,
                                  JadwalStatus.berlangsung,
                                ),
                                onHapus: () => _konfirmasiHapus(context, j),
                              ),
                            ),
                        ],
                        if (akanDatang.isNotEmpty) ...[
                          _judul('Pendampingan Akan Datang'),
                          for (final j in akanDatang.take(3))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: JadwalRingkasCard(
                                jadwal: j,
                                onLihatDetail: () => _bukaJadwal(
                                  context,
                                  JadwalStatus.akanDatang,
                                ),
                                onHapus: () => _konfirmasiHapus(context, j),
                              ),
                            ),
                          if (akanDatang.length > 3)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _bukaJadwal(context),
                                child: const Text('Lihat semua'),
                              ),
                            ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
