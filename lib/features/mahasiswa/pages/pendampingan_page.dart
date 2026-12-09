import 'package:flutter/material.dart';

import '../core/mhs_colors.dart';
import '../data/pendampingan_model.dart';
import '../data/pendampingan_store.dart';
import '../widgets/mhs_bars.dart';
import '../widgets/pendampingan_kosong.dart';

const Color _biruPendampingan = Color(0xFF0057C2);

class PendampinganPage extends StatefulWidget {
  const PendampinganPage({
    super.key,
    this.statusAwal = PendampinganStatus.akanDatang,
  });

  final PendampinganStatus statusAwal;

  @override
  State<PendampinganPage> createState() => _PendampinganPageState();
}

class _PendampinganPageState extends State<PendampinganPage> {
  late PendampinganStatus _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.statusAwal;
  }

  @override
  Widget build(BuildContext context) {
    final store = PendampinganStore.instance;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final daftar = store.daftar(_tab);

        return Scaffold(
          backgroundColor: MhsColors.white,
          body: Column(
            children: [
              const MhsSubAppBar(logoDiKanan: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  children: [
                    const Text(
                      'Jadwal Pendampingan',
                      textAlign: TextAlign.center,
                      style: MhsText.h2,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Lihat jadwal sesi pendampingan akademik kamu',
                      textAlign: TextAlign.center,
                      style: MhsText.body,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _TabPendampingan(
                          label: 'Akan Datang',
                          jumlah: store
                              .daftar(PendampinganStatus.akanDatang)
                              .length,
                          aktif: _tab == PendampinganStatus.akanDatang,
                          onTap: () => setState(
                            () => _tab = PendampinganStatus.akanDatang,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TabPendampingan(
                          label: 'Berlangsung',
                          jumlah: store
                              .daftar(PendampinganStatus.berlangsung)
                              .length,
                          aktif: _tab == PendampinganStatus.berlangsung,
                          onTap: () => setState(
                            () => _tab = PendampinganStatus.berlangsung,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TabPendampingan(
                          label: 'Selesai',
                          jumlah: store
                              .daftar(PendampinganStatus.selesai)
                              .length,
                          aktif: _tab == PendampinganStatus.selesai,
                          onTap: () =>
                              setState(() => _tab = PendampinganStatus.selesai),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (store.sedangMemuat && store.semua.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(28),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (store.pesanError != null && store.semua.isEmpty)
                      _PesanKosong(
                        ikon: Icons.cloud_off_outlined,
                        pesan: 'Data pendampingan belum dapat dimuat.',
                      )
                    else if (daftar.isEmpty)
                      const PendampinganKosong()
                    else
                      for (final item in daftar)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _KartuPendampingan(item: item),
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

class _KartuPendampingan extends StatelessWidget {
  const _KartuPendampingan({required this.item});

  final Pendampingan item;

  @override
  Widget build(BuildContext context) {
    final status = item.statusPada();
    final warnaStatus = status == PendampinganStatus.berlangsung
        ? const Color(0xFFFF8A00)
        : status == PendampinganStatus.selesai
        ? const Color(0xFF239B62)
        : _biruPendampingan;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6FA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: _biruPendampingan,
                size: 21,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.hariTanggal,
                  style: const TextStyle(
                    color: MhsColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: warnaStatus.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.labelStatus,
                  style: TextStyle(
                    color: warnaStatus,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.namaPendamping,
            style: const TextStyle(
              color: MhsColors.navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${item.nimPendamping} Ã¢â‚¬Â¢ ${item.prodiPendamping}',
            style: MhsText.body,
          ),
          const SizedBox(height: 14),
          _InfoPendampingan(
            ikon: Icons.access_time_rounded,
            teks: item.rentangJam,
          ),
          const SizedBox(height: 8),
          _InfoPendampingan(
            ikon: Icons.location_on_outlined,
            teks: item.lokasi,
          ),
        ],
      ),
    );
  }
}

class _InfoPendampingan extends StatelessWidget {
  const _InfoPendampingan({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, size: 17, color: _biruPendampingan),
        const SizedBox(width: 8),
        Expanded(child: Text(teks, style: MhsText.body)),
      ],
    );
  }
}

class _TabPendampingan extends StatelessWidget {
  const _TabPendampingan({
    required this.label,
    required this.jumlah,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final int jumlah;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warnaTeks = aktif ? Colors.white : MhsColors.navy;
    final warnaIkon = aktif ? Colors.white : const Color(0xFF3B82F6);

    final IconData ikon = switch (label) {
      'Akan Datang' => Icons.calendar_month_outlined,
      'Berlangsung' => Icons.sync,
      'Selesai' => Icons.check_circle_outline,
      _ => Icons.circle_outlined,
    };

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: aktif ? const Color(0xFF0052CC) : const Color(0xFFE6F0FF),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: MhsColors.navy.withAlpha(46),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(ikon, size: 18, color: warnaIkon),
                  const SizedBox(width: 5),
                  Text(
                    '$label (${jumlah == 0 ? '-' : jumlah})',
                    style: TextStyle(
                      color: warnaTeks,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PesanKosong extends StatelessWidget {
  const _PesanKosong({required this.ikon, required this.pesan});

  final IconData ikon;
  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
      child: Column(
        children: [
          Icon(ikon, size: 48, color: const Color(0xFF9AAAC2)),
          const SizedBox(height: 12),
          Text(pesan, textAlign: TextAlign.center, style: MhsText.body),
        ],
      ),
    );
  }
}
