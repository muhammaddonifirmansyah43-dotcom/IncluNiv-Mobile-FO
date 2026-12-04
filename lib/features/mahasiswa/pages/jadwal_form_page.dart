
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format_waktu.dart';
import '../core/mhs_colors.dart';
import '../data/jadwal_model.dart';
import '../data/jadwal_store.dart';
import '../widgets/mhs_bars.dart';
import '../widgets/mhs_button.dart';

class JadwalFormPage extends StatefulWidget {
  const JadwalFormPage({super.key, this.onSimpan});

  /// Jika diisi, jadwal diserahkan ke callback ini.
  final void Function(Jadwal jadwal)? onSimpan;

  @override
  State<JadwalFormPage> createState() => _JadwalFormPageState();
}

class _JadwalFormPageState extends State<JadwalFormPage> {
  static const String _pesanWajib = 'Wajib diisi';

  final _mk = TextEditingController();
  final _gedung = TextEditingController();
  final _ruang = TextEditingController();

  final _jamMulaiController = TextEditingController();
  final _jamSelesaiController = TextEditingController();

  String? _hari;
  TimeOfDay? _mulai;
  TimeOfDay? _selesai;

  Map<String, String> _error = {};
  bool _sedangMenyimpan = false;

  @override
  void dispose() {
    _mk.dispose();
    _gedung.dispose();
    _ruang.dispose();
    _jamMulaiController.dispose();
    _jamSelesaiController.dispose();
    super.dispose();
  }

  int _menit(TimeOfDay t) => t.hour * 60 + t.minute;

  void _hapusError(String kunci) {
    if (_error.containsKey(kunci)) {
      setState(() => _error = Map.of(_error)..remove(kunci));
    }
  }

  void _ubahJam(String value, {required bool mulai}) {
    final cocok =
        RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(value);

    TimeOfDay? waktu;

    if (cocok != null) {
      waktu = TimeOfDay(
        hour: int.parse(cocok.group(1)!),
        minute: int.parse(cocok.group(2)!),
      );
    }

    setState(() {
      if (mulai) {
        _mulai = waktu;
      } else {
        _selesai = waktu;
      }

      if (waktu != null) {
        _error = Map.of(_error)
          ..remove(mulai ? 'mulai' : 'selesai');
      }
    });
  }

  bool _validasi() {
    final e = <String, String>{};

    if (_mk.text.trim().isEmpty) {
      e['mk'] = _pesanWajib;
    }

    if (_hari == null) {
      e['hari'] = _pesanWajib;
    }

    if (_jamMulaiController.text.trim().isEmpty) {
      e['mulai'] = _pesanWajib;
    } else if (_mulai == null) {
      e['mulai'] = 'Format HH:mm (00:00–23:59)';
    }

    if (_jamSelesaiController.text.trim().isEmpty) {
      e['selesai'] = _pesanWajib;
    } else if (_selesai == null) {
      e['selesai'] = 'Format HH:mm (00:00–23:59)';
    } else if (_mulai != null &&
        _menit(_selesai!) <= _menit(_mulai!)) {
      e['selesai'] = 'Harus setelah jam mulai';
    }

    if (_gedung.text.trim().isEmpty) {
      e['gedung'] = _pesanWajib;
    }

    if (_ruang.text.trim().isEmpty) {
      e['ruang'] = _pesanWajib;
    }

    setState(() => _error = e);
    return e.isEmpty;
  }

  /// Menyimpan jadwal rutin ke backend.
  Future<void> _simpan() async {
    if (_sedangMenyimpan || !_validasi()) return;

    setState(() => _sedangMenyimpan = true);

    final jadwal = Jadwal(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      mataKuliah: _mk.text.trim(),
      hari: _hari!,
      jamMulai: _mulai!,
      jamSelesai: _selesai!,
      gedung: _gedung.text.trim(),
      ruangan: _ruang.text.trim(),
      pendamping: Pendamping.contoh,
    );

    try {
      late final Jadwal hasil;

      if (widget.onSimpan != null) {
        widget.onSimpan!(jadwal);
        hasil = jadwal;
      } else {
        hasil = await JadwalStore.instance.tambah(jadwal);
      }

      if (!mounted) return;

      Navigator.of(context).pop(hasil);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan jadwal: $e'),
          backgroundColor: MhsColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sedangMenyimpan = false);
      }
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: MhsColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: MhsColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: MhsColors.shadow,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text('Jadwal Kuliah', style: MhsText.h2),
                    ),
                    const SizedBox(height: 4),
                    const Center(
                      child: Text(
                        'Kelola sesi pendampingan akademik mahasiswa',
                        style: MhsText.body,
                      ),
                    ),
                    const SizedBox(height: 18),

                    _Kolom(
                      label: 'Nama Mata Kuliah',
                      error: _error['mk'],
                      child: _InputTeks(
                        controller: _mk,
                        hint: 'Contoh: Interaksi Manusia & Komputer',
                        adaError: _error.containsKey('mk'),
                        onChanged: (_) => _hapusError('mk'),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Hari menggunakan lebar penuh karena tanggal dihapus.
                    _Kolom(
                      label: 'Hari Pertemuan',
                      error: _error['hari'],
                      child: _KotakDropdown(
                        nilai: _hari,
                        hint: 'Pilih hari',
                        adaError: _error.containsKey('hari'),
                        onChanged: (v) {
                          if (v == null) return;

                          setState(() {
                            _hari = v;
                            _error = Map.of(_error)..remove('hari');
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 14),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _Kolom(
                            label: 'Jam Mulai',
                            error: _error['mulai'],
                            child: _InputJam(
                              controller: _jamMulaiController,
                              adaError: _error.containsKey('mulai'),
                              onChanged: (value) {
                                _ubahJam(value, mulai: true);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Kolom(
                            label: 'Jam Selesai',
                            error: _error['selesai'],
                            child: _InputJam(
                              controller: _jamSelesaiController,
                              adaError: _error.containsKey('selesai'),
                              onChanged: (value) {
                                _ubahJam(value, mulai: false);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _Kolom(
                            label: 'Gedung',
                            error: _error['gedung'],
                            child: _InputTeks(
                              controller: _gedung,
                              hint: 'Gedung Fasilkom A',
                              adaError: _error.containsKey('gedung'),
                              onChanged: (_) => _hapusError('gedung'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Kolom(
                            label: 'Ruangan / Lab',
                            error: _error['ruang'],
                            child: _InputTeks(
                              controller: _ruang,
                              hint: 'Lab R.304 Lt. 3',
                              adaError: _error.containsKey('ruang'),
                              onChanged: (_) => _hapusError('ruang'),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    if (_error.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0x1AE53935),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Ada ${_error.length} bagian yang belum terisi '
                          'atau belum sesuai.',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: MhsColors.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    MhsButton(
                      label: 'Simpan Jadwal',
                      icon: Icons.check_circle_outline_rounded,
                      background: MhsColors.orange,
                      onPressed: () {
                        if (!_sedangMenyimpan) {
                          _simpan();
                        }
                      },
                    ),

                    const SizedBox(height: 10),

                    MhsButton(
                      label: 'Batal',
                      background: MhsColors.lightBlue,
                      foreground: MhsColors.navy,
                      onPressed: () {
                        if (!_sedangMenyimpan) {
                          Navigator.of(context).maybePop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kolom extends StatelessWidget {
  const _Kolom({
    required this.label,
    required this.child,
    this.error,
  });

  final String label;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: MhsText.label),
        const SizedBox(height: 6),
        child,
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error!,
              style: const TextStyle(
                fontSize: 11,
                color: MhsColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

BoxDecoration _kotak(bool adaError) => BoxDecoration(
      color: MhsColors.fieldFill,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: adaError ? MhsColors.danger : MhsColors.fieldFill,
      ),
    );

const TextStyle _isiStyle = TextStyle(
  fontFamily: MhsText.fontFamily,
  fontSize: 12.5,
  fontWeight: FontWeight.w600,
  color: MhsColors.navy,
);

const TextStyle _hintStyle = TextStyle(
  fontFamily: MhsText.fontFamily,
  fontSize: 12.5,
  color: MhsColors.hint,
);

class _InputTeks extends StatelessWidget {
  const _InputTeks({
    required this.controller,
    required this.hint,
    required this.adaError,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final bool adaError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _kotak(adaError),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: _isiStyle,
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: _hintStyle,
        ),
      ),
    );
  }
}

class _FormatJam extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digit = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digit.length > 4) {
      digit = digit.substring(0, 4);
    }

    final teks = digit.length > 2
        ? '${digit.substring(0, 2)}:${digit.substring(2)}'
        : digit;

    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}

class _InputJam extends StatelessWidget {
  const _InputJam({
    required this.controller,
    required this.adaError,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool adaError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _kotak(adaError),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.datetime,
        inputFormatters: [_FormatJam()],
        onChanged: onChanged,
        style: _isiStyle,
        decoration: const InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: '08:00',
          hintStyle: _hintStyle,
          counterText: '',
        ),
      ),
    );
  }
}

class _KotakDropdown extends StatelessWidget {
  const _KotakDropdown({
    required this.nilai,
    required this.hint,
    required this.adaError,
    required this.onChanged,
  });

  final String? nilai;
  final String hint;
  final bool adaError;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _kotak(adaError),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: nilai,
          isExpanded: true,
          hint: Text(hint, style: _hintStyle),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: MhsColors.hint,
          ),
          style: _isiStyle,
          items: [
            for (final h in daftarHari)
              DropdownMenuItem<String>(
                value: h,
                child: Text(h),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
