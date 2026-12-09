import 'package:flutter/material.dart';

const Color _navy = Color(0xFF0F2D5B);
const Color _orange = Color(0xFFFF8A00);
const Color _lightBlue = Color(0xFFEAF1FC);
const Color _blue = Color(0xFF0057C2);
const Color _muted = Color(0xFF9AA8C0);

class PendampinganKosong extends StatelessWidget {
  const PendampinganKosong({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _IlustrasiPendampingan(),
          SizedBox(height: 12),
          Text(
            'Jadwal tidak tersedia',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _orange,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Belum ada sesi pendampingan untuk kategori ini. '
            'Jadwal akan ditampilkan setelah penugasan pendamping berhasil dibuat.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, height: 1.5, color: _muted),
          ),
        ],
      ),
    );
  }
}

class _IlustrasiPendampingan extends StatelessWidget {
  const _IlustrasiPendampingan();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 200,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 6,
            child: Container(
              width: 120,
              height: 52,
              decoration: BoxDecoration(
                color: _lightBlue,
                borderRadius: BorderRadius.circular(40),
              ),
            ),
          ),
          Positioned(
            right: 6,
            top: 34,
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFD3E2FA),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 6,
            child: Container(
              height: 16,
              decoration: BoxDecoration(
                color: _lightBlue,
                borderRadius: BorderRadius.circular(40),
              ),
            ),
          ),
          Positioned(
            left: 52,
            top: 34,
            child: Container(
              width: 128,
              height: 128,
              padding: const EdgeInsets.fromLTRB(6, 18, 6, 6),
              decoration: BoxDecoration(
                color: _orange,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(child: _WajahSedih()),
              ),
            ),
          ),
          Positioned(left: 84, top: 24, child: _cincin()),
          Positioned(left: 148, top: 24, child: _cincin()),
          const Positioned(
            right: 62,
            top: 56,
            child: Icon(Icons.auto_awesome, size: 14, color: _blue),
          ),
          Positioned(
            left: 52,
            bottom: 38,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: _orange,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 54,
            bottom: 26,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _orange,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cincin() {
    return Container(
      width: 8,
      height: 22,
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _WajahSedih extends StatelessWidget {
  const _WajahSedih();

  @override
  Widget build(BuildContext context) {
    const mata = BoxDecoration(color: _muted, shape: BoxShape.circle);

    return SizedBox(
      width: 44,
      height: 32,
      child: Stack(
        children: [
          Positioned(
            left: 2,
            top: 2,
            child: Container(width: 9, height: 9, decoration: mata),
          ),
          Positioned(
            right: 2,
            top: 2,
            child: Container(width: 9, height: 9, decoration: mata),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 0,
            child: CustomPaint(
              size: const Size(20, 10),
              painter: _MulutSedihPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MulutSedihPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(size.width / 2, 0, size.width, size.height);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
