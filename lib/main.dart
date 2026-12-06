
import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'core/api/token_storage.dart';
// ==========================================
// AUTHENTICATION
// ==========================================
import 'features/auth/landing/landing_page.dart';
import 'features/auth/login/login_page.dart';
import 'features/auth/register/register_page.dart';

// STATUS AKUN DEMO / AKUN BARU
import 'shared/models/demo_auth_store.dart';

// ==========================================
// MAHASISWA DIFABEL
// ==========================================
import 'features/mahasiswa/pages/beranda_page.dart';
import 'features/mahasiswa/data/jadwal_store.dart';
// ==========================================
// PENDAMPING
// ==========================================
import 'features/pendamping/home/presentation/pages/pendamping_home_page.dart';
import 'features/pendamping/layout/pendamping_sidebar.dart';

// JADWAL KEGIATAN PENDAMPING
import 'features/pendamping/jadwal_kegiatan/pages/jadwal_kegiatan_page.dart';
import 'features/pendamping/jadwal_kegiatan/pages/jadwal_form_page.dart'
    as kegiatan;

// JADWAL PENDAMPINGAN
import 'features/pendamping/jadwal_pendampingan/presentation/pages/jadwal_pendampingan_page.dart';
import 'features/pendamping/jadwal_pendampingan/data/jadwal_dummy.dart'
    as jp;

// ==========================================
// ENTRY POINT APLIKASI
// ==========================================

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const IncluNivApp());
}

// ==========================================
// APLIKASI UTAMA INCLUNIV
// ==========================================

class IncluNivApp extends StatelessWidget {
  const IncluNivApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IncluNiv',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6),
        ),
        scaffoldBackgroundColor: Colors.white,
      ),

      // HALAMAN PERTAMA
      initialRoute: '/',

      // ====================================
      // ROUTING UTAMA
      // ====================================
      routes: {
        // LANDING PAGE
        '/': (context) => LandingPage(
              onRegister: () {
                Navigator.of(context).pushNamed(
                  '/register',
                );
              },
              onLogin: () {
                Navigator.of(context).pushNamed(
                  '/login',
                );
              },
            ),

        // ==================================
        // REGISTER
        // ==================================
        '/register': (context) => RegisterPage(
              onLogin: () {
                Navigator.of(context).pushReplacementNamed(
                  '/login',
                );
              },

              onRegistered: () {
                Navigator.of(context).pushReplacementNamed(
                  '/login',
                );
              },
            ),

        // ==================================
        // LOGIN
        // ==================================
        '/login': (context) => LoginPage(
              onRegister: () {
                Navigator.of(context).pushNamed(
                  '/register',
                );
              },

              
onLoginSuccess: (role) {
  // MENGATUR DATA DASHBOARD MAHASISWA
  if (role == 'Mahasiswa') {
    if (DemoAuthStore.instance.isDemoMahasiswaLogin) {
      // Akun Demo: tampilkan data dummy.
      JadwalStore.instance.isiDataContoh();
    } else {
      // Akun baru: dashboard tetap kosong.
      JadwalStore.instance.kosongkan();
    }
  }

  // MENENTUKAN BERANDA SESUAI AKTOR
  final tujuan = role == 'Pendamping'
      ? '/pendamping'
      : '/mahasiswa';

  // HAPUS RIWAYAT HALAMAN LOGIN
  Navigator.of(context).pushNamedAndRemoveUntil(
    tujuan,
    (route) => false,
  );
},

            ),

        // ==================================
        // BERANDA MAHASISWA DIFABEL
        // ==================================
        '/mahasiswa': (context) =>
            const BerandaMahasiswaPage(),

        // ==================================
        // BERANDA PENDAMPING
        // ==================================
        '/pendamping': (context) =>
            _PendampingAuthGate(
              onLogout: () async {
  try {
    // CEK JWT SEBELUM LOGOUT
    final tokenSebelum = await TokenStorage.getToken();

    debugPrint(
      'JWT SEBELUM LOGOUT: ${tokenSebelum != null && tokenSebelum.isNotEmpty ? "ADA" : "TIDAK ADA"}',
    );

    // PROSES LOGOUT
    await AuthService.logout();

    // CEK JWT SETELAH LOGOUT
    final tokenSesudah = await TokenStorage.getToken();

    debugPrint(
      'JWT SETELAH LOGOUT: ${tokenSesudah != null && tokenSesudah.isNotEmpty ? "MASIH ADA" : "TERHAPUS"}',
    );

    if (!context.mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );

                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                } catch (error) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Gagal keluar dari akun. Silakan coba lagi.',
                      ),
                    ),
                  );
                }
              },
            ),
      },
    );
  }
}

// ==========================================
// INTEGRASI BERANDA DAN SIDEBAR PENDAMPING
// ==========================================

class _BerandaPendampingTerintegrasi
    extends StatelessWidget {
  final VoidCallback onLogout;

  const _BerandaPendampingTerintegrasi({
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    // ====================================
    // CEK STATUS AKUN PENDAMPING
    // ====================================

    final bool isNewPendamping =
        DemoAuthStore.instance.isNewPendampingLogin;

    // ====================================
    // FUNGSI BUKA JADWAL PENDAMPINGAN
    // ====================================

    void openJadwal([
      jp.JadwalStatus tab = jp.JadwalStatus.akanDatang,
    ]) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => JadwalPendampinganPage(
            initialTab: tab,
          ),
        ),
      );
    }

    // ====================================
    // LAYOUT BERANDA PENDAMPING
    // ====================================

    return PendampingHomeShell(
      // LOGOUT KEMBALI KE LANDING
      onLogoutConfirmed: onLogout,

      // ==================================
      // MENU SIDEBAR PENDAMPING
      // ==================================
      additionalPages: {
        // JADWAL KEGIATAN
        PendampingMenu.jadwalKegiatan: (_) =>
            const JadwalKegiatanPage(),

        // PENGISIAN JADWAL
        PendampingMenu.pengisianJadwal: (_) =>
            const kegiatan.JadwalFormPage(),

        // JADWAL PENDAMPINGAN
        PendampingMenu.jadwalPendampingan: (_) =>
            const JadwalPendampinganPage(),
      },

      // ==================================
      // BERANDA ASLI NAURA
      // ==================================
      child: PendampingHomePage(
        // MENCEGAH DOUBLE APPBAR
        showAppBar: false,
        onJadwalPerkuliahanTap: () {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const kegiatan.JadwalFormPage(),
    ),
  );
},

        // =================================
        // PERBEDAAN AKUN BARU DAN AKUN DEMO
        // =================================
        //
        // TRUE  = DASHBOARD KOSONG
        // FALSE = DASHBOARD BERISI DATA
        //
        isNewAccount: isNewPendamping,

        // =================================
        // KARTU AKAN DATANG
        // =================================
        onAkanDatangTap: () {
          openJadwal();
        },

        // =================================
        // KARTU BERLANGSUNG
        // =================================
        onBerlangsungTap: () {
          openJadwal(
            jp.JadwalStatus.berlangsung,
          );
        },

        // =================================
        // KARTU SELESAI
        // =================================
        onSelesaiTap: () {
          openJadwal(
            jp.JadwalStatus.selesai,
          );
        },

        // =================================
        // DETAIL PENDAMPINGAN BERLANGSUNG
        // =================================
        onOngoingDetailTap: () {
          openJadwal(
            jp.JadwalStatus.berlangsung,
          );
        },

        // =================================
        // DETAIL PENDAMPINGAN SELANJUTNYA
        // =================================
        onNextDetailTap: () {
          openJadwal();
        },
      ),
    );
  }
}

// ==========================================
// PROTEKSI HALAMAN PENDAMPING
// ==========================================

class _PendampingAuthGate extends StatefulWidget {
  final VoidCallback onLogout;

  const _PendampingAuthGate({
    required this.onLogout,
  });

  @override
  State<_PendampingAuthGate> createState() =>
      _PendampingAuthGateState();
}

class _PendampingAuthGateState
    extends State<_PendampingAuthGate> {

  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    try {
      final token = await TokenStorage.getToken();

      if (!mounted) return;

      if (token == null || token.isEmpty) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
        return;
      }

      setState(() {
        _isAuthenticated = true;
      });
    } catch (error) {
      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return _BerandaPendampingTerintegrasi(
      onLogout: widget.onLogout,
    );
  }
}