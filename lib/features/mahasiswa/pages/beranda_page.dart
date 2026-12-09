import 'package:flutter/material.dart';

import '../core/mhs_colors.dart';
import '../data/jadwal_model.dart';
import '../data/profil_store.dart';
import '../data/pendampingan_model.dart';
import '../data/pendampingan_store.dart';
import '../widgets/jadwal_kosong.dart';
import '../widgets/mhs_bars.dart';
import '../widgets/mhs_button.dart';
import '../widgets/stat_card.dart';
import 'jadwal_page.dart';
import 'pendampingan_page.dart';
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

  void _bukaPendampingan(
    BuildContext context, [
    PendampinganStatus status = PendampinganStatus.akanDatang,
  ]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PendampinganPage(statusAwal: status),
      ),
    );
  }

  Widget _judul(String teks) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(teks, style: MhsText.section),
  );

  @override
  Widget build(BuildContext context) {
    final pendampinganStore = PendampinganStore.instance;
    final profil = ProfilStore.instance;

    return Scaffold(
      backgroundColor: MhsColors.white,
      body: AnimatedBuilder(
        animation: Listenable.merge([pendampinganStore, profil]),
        builder: (context, _) {
          final berlangsung = pendampinganStore.daftar(
            PendampinganStatus.berlangsung,
          );
          final akanDatang = pendampinganStore.daftar(
            PendampinganStatus.akanDatang,
          );
          final selesai = pendampinganStore.daftar(PendampinganStatus.selesai);
          final kosong = pendampinganStore.kosong;
          String angka(int jumlah) => kosong ? '-' : jumlah.toString();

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

                      // Statistik khusus jadwal pendampingan.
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
                              onTap: () => _bukaPendampingan(context),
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
                              onTap: () => _bukaPendampingan(
                                context,
                                PendampinganStatus.berlangsung,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MhsStatCard(
                              icon: Icons.check_rounded,
                              iconBackground: const Color(0x33FFFFFF),
                              iconColor: MhsColors.white,
                              value: angka(selesai.length),
                              label: 'Selesai',
                              background: MhsColors.navy,
                              valueColor: MhsColors.white,
                              labelColor: MhsColors.white,
                              onTap: () => _bukaPendampingan(
                                context,
                                PendampinganStatus.selesai,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: MhsButton(
                              label: 'Jadwal Kegiatan',
                              icon: Icons.event_note_rounded,
                              background: _biruTombol,
                              onPressed: () => _bukaJadwal(context),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MhsButton(
                              label: 'Jadwal Pendampingan',
                              icon: Icons.groups_rounded,
                              background: MhsColors.orange,
                              onPressed: () => _bukaPendampingan(context),
                            ),
                          ),
                        ],
                      ),
                      if (pendampinganStore.sedangMemuat &&
                          pendampinganStore.semua.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (pendampinganStore.pesanError != null &&
                          pendampinganStore.semua.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Center(
                            child: Text(
                              'Data pendampingan belum dapat dimuat.',
                              textAlign: TextAlign.center,
                              style: MhsText.body,
                            ),
                          ),
                        )
                      else if (berlangsung.isEmpty && akanDatang.isEmpty)
                        Center(
                          child: JadwalKosongView(
                            pesan:
                                'Belum ada pendampingan yang sedang '
                                'berlangsung atau akan datang.',
                          ),
                        )
                      else ...[
                        if (berlangsung.isNotEmpty) ...[
                          _judul('Pendampingan Sedang Berlangsung'),
                          for (final item in berlangsung)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _KartuPendampinganRingkas(
                                item: item,
                                onTap: () => _bukaPendampingan(
                                  context,
                                  PendampinganStatus.berlangsung,
                                ),
                              ),
                            ),
                        ],
                        if (akanDatang.isNotEmpty) ...[
                          _judul('Pendampingan Akan Datang'),
                          for (final item in akanDatang.take(3))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _KartuPendampinganRingkas(
                                item: item,
                                onTap: () => _bukaPendampingan(context),
                              ),
                            ),
                          if (akanDatang.length > 3)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _bukaPendampingan(context),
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

class _KartuPendampinganRingkas extends StatelessWidget {
  const _KartuPendampinganRingkas({required this.item, required this.onTap});

  final Pendampingan item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = item.statusPada();
    final warna = status == PendampinganStatus.berlangsung
        ? MhsColors.orange
        : const Color(0xFF0057C2);

    return Material(
      color: const Color(0xFFEEF3FF),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDCE6FA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.namaPendamping,
                      style: const TextStyle(
                        color: MhsColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.labelStatus,
                      style: TextStyle(
                        color: warna,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _InfoRingkas(
                ikon: Icons.calendar_today_rounded,
                teks: item.hariTanggal,
              ),
              const SizedBox(height: 7),
              _InfoRingkas(
                ikon: Icons.access_time_rounded,
                teks: item.rentangJam,
              ),
              const SizedBox(height: 7),
              _InfoRingkas(ikon: Icons.location_on_outlined, teks: item.lokasi),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRingkas extends StatelessWidget {
  const _InfoRingkas({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, size: 16, color: MhsColors.blue),
        const SizedBox(width: 8),
        Expanded(child: Text(teks, style: MhsText.body)),
      ],
    );
  }
}
