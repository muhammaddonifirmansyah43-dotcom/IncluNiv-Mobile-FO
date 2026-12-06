
import 'package:flutter/material.dart';

import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/app_illustration.dart';
import '../register/register_page.dart';
import '../../../services/auth_service.dart';
import '../../../core/api/api_client.dart';
import '../../../shared/models/demo_auth_store.dart';
// =============================================
// WARNA APLIKASI
// =============================================

class _AuthColors {
  static const navy = Color(0xFF0F2D5B);
  static const blue = Color(0xFF3B82F6);
  static const orange = Color(0xFFF97316);
  static const input = Color(0xFFEEF2FF);
  static const red = Color(0xFFE53935);
}

// =============================================
// BACKGROUND LOGIN DAN LUPA KATA SANDI
// =============================================

class _AuthBackground extends StatelessWidget {
  final Widget child;

  const _AuthBackground({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: -46,
            right: 7,
            child: _circle(
              95,
              const Color(0xFFDCE8FF),
            ),
          ),

          Positioned(
            top: 35,
            right: -45,
            child: _circle(
              90,
              const Color(0xFFFFE7D6),
            ),
          ),

          Positioned(
            top: 220,
            left: -55,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _AuthColors.orange,
                  width: 5,
                ),
              ),
            ),
          ),

          Positioned(
            top: 285,
            right: 29,
            child: _circle(
              23,
              _AuthColors.input,
            ),
          ),

          Positioned(
            bottom: -60,
            right: -42,
            child: _circle(
              130,
              const Color(0xFFDCE8FF),
            ),
          ),

          Positioned(
            bottom: -84,
            left: -45,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _AuthColors.navy,
                  width: 5,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

// =============================================
// LOGO DAN ILUSTRASI GLOBAL
// =============================================

class _AuthBrand extends StatelessWidget {
  const _AuthBrand();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppLogo(fontSize: 30),
        SizedBox(height: 12),
        AppIllustration(size: 148),
      ],
    );
  }
}

// =============================================
// HALAMAN LOGIN
// =============================================

class LoginPage extends StatefulWidget {
  final VoidCallback? onRegister;
  final Future<void> Function(String role)? onLoginSuccess;

  const LoginPage({
    super.key,
    this.onRegister,
    this.onLoginSuccess,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
 

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  String? _emailError;
  String? _passwordError;
  String? _loginError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  // =========================================
  // VALIDASI DAN PROSES LOGIN
  // =========================================

 


Future<void> _login(String selectedRole) async {
  if (_isLoading) return;

  final email = _emailController.text.trim();
  final password = _passwordController.text;

  // Validasi input
  setState(() {
    _emailError = email.isEmpty
        ? 'Email wajib diisi'
        : !RegExp(
            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
          ).hasMatch(email)
            ? 'Format email tidak valid'
            : null;

    _passwordError =
        password.isEmpty ? 'Password wajib diisi' : null;

    _loginError = null;
  });

  if (_emailError != null ||
      _passwordError != null) {
    return;
  }

  FocusScope.of(context).unfocus();

  setState(() {
    _isLoading = true;
  });

  try {
    // Login melalui backend Express
    final expectedRole =
    selectedRole == 'Mahasiswa Disabilitas'
        ? 'STUDENT'
        : 'MENTOR';

await AuthService.login(
  email: email,
  password: password,
  expectedRole: expectedRole,
);

// Tandai sesi Pendamping yang berhasil login melalui backend.
DemoAuthStore.instance.isBackendPendampingLogin =
    selectedRole == 'Pendamping';

    if (!mounted) return;

    // Role yang dikirim backend
    

    // Sesuaikan dengan tombol login yang dipilih


    // Login berhasil
    if (widget.onLoginSuccess != null) {
      await widget.onLoginSuccess!(selectedRole);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _AuthColors.navy,
        content: Text(
          'Login sebagai $selectedRole berhasil.',
        ),
      ),
    );
  } on ApiException catch (error) {
    if (!mounted) return;

    setState(() {
      _loginError = error.message;
    });
  } catch (error) {
    if (!mounted) return;

    setState(() {
      _loginError =
          'Login gagal. Periksa koneksi atau data akun.';
    });
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}


  // =========================================
  // NAVIGASI KE REGISTER
  // =========================================

  void _openRegister() {
    if (widget.onRegister != null) {
      widget.onRegister!();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (registerContext) => RegisterPage(
          onLogin: () {
            Navigator.of(registerContext).pop();
          },
          onRegistered: () {
            Navigator.of(registerContext).pop();
          },
        ),
      ),
    );
  }

  // =========================================
  // NAVIGASI KE LUPA KATA SANDI
  // =========================================

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ForgotPasswordPage(),
      ),
    );
  }

  // =========================================
  // KOMPONEN INPUT LOGIN
  // =========================================

 Widget _input({
  required String label,
  required String hint,
  required TextEditingController controller,
  required IconData icon,
  required String? error,
  required ValueChanged<String> onChanged,
  bool obscure = false,
  Widget? suffix,
  TextInputType type = TextInputType.text,

}) {
    final hasError = error != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: _AuthColors.navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            if (hasError)
              Flexible(
                child: Text(
                  error,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _AuthColors.red,
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 7),

        SizedBox(
          height: 47,
          child: TextField(
 
  controller: controller,

  // Tambahan agar input tetap bisa diedit.
  enabled: true,
  readOnly: false,
  enableInteractiveSelection: true,

  keyboardType: type,
  obscureText: obscure,
  onChanged: onChanged,
            style: const TextStyle(
              fontSize: 12,
              color: _AuthColors.navy,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFFADB6C8),
                fontSize: 11,
              ),

              prefixIcon: Icon(
                icon,
                color: _AuthColors.blue,
                size: 19,
              ),

              suffixIcon: suffix,

              filled: true,
              fillColor: _AuthColors.input,

              contentPadding:
                  const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 10,
              ),

              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: hasError
                      ? _AuthColors.red
                      : const Color(0xFFD9DDEB),
                ),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: hasError
                      ? _AuthColors.red
                      : _AuthColors.blue,
                  width: 1.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================================
  // TOMBOL LOGIN SESUAI AKTOR
  // =========================================

  Widget _loginButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              const Color(0xFF0057BF),
          foregroundColor: Colors.white,
          elevation: 1,
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white,
              child: Icon(
                icon,
                color: const Color(0xFF0057BF),
                size: 17,
              ),
            ),

            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 28),
          ],
        ),
      ),
    );
  }

  // =========================================
  // TAMPILAN LOGIN
  // =========================================

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final compact = height < 690;

    return _AuthBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          35, 0, 35, 35,
        ),
        children: [
          SizedBox(
            height: compact ? 20 : 100,
          ),

          const _AuthBrand(),

          SizedBox(
            height: compact ? 14 : 22,
          ),

          // INPUT NIM
          _input(
            label: 'Email',
            hint: 'Contoh: nama_anda@student.ub.ac.id',
            controller: _emailController,
            icon: Icons.badge_outlined,
            type: TextInputType.emailAddress,
            error: _emailError,
            onChanged: (_) {
              setState(() {
                _emailError = null;
                _loginError = null;
              });
            },
          ),

          const SizedBox(height: 18),

          // INPUT PASSWORD
          _input(
            label: 'Password / Kata Sandi',
            hint: 'Masukkan kata sandi akun',
            controller: _passwordController,
            icon: Icons.lock_outline,
            obscure: _obscurePassword,
            error: _passwordError,
            onChanged: (_) {
              setState(() {
                _passwordError = null;
                _loginError = null;
              });
            },

            suffix: IconButton(
              tooltip: _obscurePassword
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _AuthColors.blue,
                size: 19,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword =
                      !_obscurePassword;
                });
              },
            ),
          ),

          // PESAN LOGIN SALAH
          // RUANG TETAP AGAR FORM TIDAK BERGESER
          SizedBox(
            height: 24,
            child: _loginError == null
                ? null
                : Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: _AuthColors.red,
                        size: 15,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          _loginError!,
                          style: const TextStyle(
                            color: _AuthColors.red,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          // INGAT SAYA DAN LUPA PASSWORD
          Row(
            children: [
              SizedBox(
                height: 28,
                width: 28,
                child: Checkbox(
                  value: _rememberMe,
                  activeColor: _AuthColors.blue,
                  onChanged: (value) {
                    setState(() {
                      _rememberMe = value ?? false;
                    });
                  },
                ),
              ),

              const SizedBox(width: 4),

              const Expanded(
                child: Text(
                  'Ingat Saya',
                  style: TextStyle(
                    color: _AuthColors.navy,
                    fontSize: 11,
                  ),
                ),
              ),

              TextButton(
                onPressed: _openForgotPassword,
                child: const Text(
                  'Lupa Kata Sandi?',
                  style: TextStyle(
                    color: _AuthColors.blue,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // LOGIN MAHASISWA DIFABEL
          _loginButton(
            label:
                'Masuk sebagai Mahasiswa Disabilitas',
            icon: Icons.accessible_forward,
            onPressed: () {
              _login('Mahasiswa Disabilitas');
            },
          ),

          const SizedBox(height: 13),

          // LOGIN PENDAMPING
          _loginButton(
            label: 'Masuk sebagai Pendamping',
            icon: Icons.support_agent_outlined,
            onPressed: () {
              _login('Pendamping');
            },
          ),

          const SizedBox(height: 26),

          const Row(
            children: [
              Expanded(
                child: Divider(
                  color: Color(0xFFE3E8F2),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 14,
                ),
                child: Text(
                  'ATAU',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ),

              Expanded(
                child: Divider(
                  color: Color(0xFFE3E8F2),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          // TOMBOL KE REGISTER
          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              const Text(
                'Belum memiliki akun? ',
                style: TextStyle(
                  color: Color(0xFF777777),
                  fontSize: 11,
                ),
              ),

              GestureDetector(
                onTap: _openRegister,
                child: const Text(
                  'Registrasi',
                  style: TextStyle(
                    color: _AuthColors.blue,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =============================================
// HALAMAN LUPA KATA SANDI
// =============================================


class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState
    extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();

  String? _emailError;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // =========================================
  // VALIDASI DAN PENGIRIMAN EMAIL RESET
  // =========================================

  Future<void> _submitReset() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();

    setState(() {
      if (email.isEmpty) {
        _emailError = 'Wajib diisi';
      } else if (!RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      ).hasMatch(email)) {
        _emailError = 'Email tidak valid';
      } else {
        _emailError = null;
      }
    });

    if (_emailError != null) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      // Mengirim permintaan reset ke Backend.
      // Backend tetap menggunakan SMTP yang sama.
      await AuthService.forgotPassword(
        email: email,
      );

      if (!mounted) return;

      // Email berhasil diproses oleh Backend.
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 28,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                20, 28, 20, 23,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: Color(0xFF18C51B),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 47,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Permintaan reset berhasil',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 9),

                  const Text(
                    'Jika email terdaftar, tautan untuk '
                    'mengatur ulang kata sandi akan '
                    'dikirim. Silakan periksa kotak masuk '
                    'atau folder spam Gmail Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF0F2D5B),
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 19),

                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();

                        if (mounted &&
                            Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0057BF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Kembali ke halaman login',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFE53935),
          content: Text(error.message),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFE53935),
          content: Text(
            'Gagal mengirim permintaan. '
            'Periksa koneksi dan coba kembali.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // =========================================
  // TAMPILAN LUPA KATA SANDI
  // =========================================

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).height < 690;

    return _AuthBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          35, 0, 35, 35,
        ),
        children: [
          SizedBox(
            height: compact ? 20 : 100,
          ),

          const _AuthBrand(),

          SizedBox(
            height: compact ? 24 : 54,
          ),

          const Text(
            'Lupa kata sandi?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Masukkan username atau email yang\n'
            'terdaftar pada akun anda',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _AuthColors.navy,
              fontSize: 12,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 44),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Email Mahasiswa UB',
                  style: TextStyle(
                    color: _AuthColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              if (_emailError != null)
                Text(
                  _emailError!,
                  style: const TextStyle(
                    color: _AuthColors.red,
                    fontSize: 10,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          SizedBox(
            height: 47,
            child: TextField(
              controller: _emailController,
              enabled: !_isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submitReset(),
              onChanged: (_) {
                if (_emailError != null) {
                  setState(() {
                    _emailError = null;
                  });
                }
              },
              decoration: InputDecoration(
                hintText: 'nama_anda@student.ub.ac.id',
                hintStyle: const TextStyle(
                  color: Color(0xFFADB6C8),
                  fontSize: 11,
                ),
                prefixIcon: const Icon(
                  Icons.alternate_email,
                  color: _AuthColors.blue,
                  size: 19,
                ),
                filled: true,
                fillColor: _AuthColors.input,
                contentPadding:
                    const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: _emailError == null
                        ? const Color(0xFFD9DDEB)
                        : _AuthColors.red,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: _AuthColors.blue,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 45,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitReset,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0057BF),
               disabledBackgroundColor:
    const Color(0xFF0057BF).withValues(alpha: 0.6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 19,
                      width: 19,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.accessible_forward,
                          size: 19,
                        ),
                        SizedBox(width: 9),
                        Text(
                          'Lanjutkan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

