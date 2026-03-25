// ─────────────────────────────────────────────────────────────────────────────
//  qr_scanner_screen.dart  (FRONTEND)
//
//  SETUP:
//  1. Add to pubspec.yaml:
//       mobile_scanner: ^5.2.3
//       permission_handler: ^11.3.1
//       http: ^1.2.0
//
//  2. Add to AndroidManifest.xml (inside <manifest>):
//       <uses-permission android:name="android.permission.CAMERA" />
//       <uses-permission android:name="android.permission.INTERNET" />
//
//  3. Run: flutter pub get
//
//  4. Set your API base URL below ↓
//
//  5. Drop this file anywhere in lib/ and navigate to it:
//       Navigator.push(context,
//         MaterialPageRoute(builder: (_) => const QRScannerScreen()));
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

// ── 🔧 CONFIG — update this to your Laravel server URL ───────────────────────
const _apiBase = 'https://metro-dz.onrender.com'; // e.g. http://your-domain.com
// ─────────────────────────────────────────────────────────────────────────────

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with WidgetsBindingObserver {
  static const _cyan = Color(0xFF00E5FF);
  static const _dark = Color(0xFF0D1B26);

  late final MobileScannerController _camera = MobileScannerController(
    formats: [BarcodeFormat.qrCode],
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.normal,
  );

  bool _hasPermission = false;
  bool _torchOn = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_camera.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      _camera.start();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _camera.stop();
    }
  }

  Future<void> _requestPermission() async {
    final result = await Permission.camera.request();
    if (mounted) setState(() => _hasPermission = result.isGranted);
  }

  // ── Scan detected ─────────────────────────────────────────────────────────
  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null || raw.isEmpty) return;

    _busy = true;
    await _camera.stop();
    HapticFeedback.mediumImpact();
    if (mounted) setState(() {}); // refresh hint text to "Validating…"

    final result = await _validateWithApi(raw);
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      builder:
          (_) => _ResultSheet(
            isValid: result.isValid,
            message: result.message,
            errorCode: result.errorCode,
            onScanAgain: () {
              Navigator.pop(context);
              setState(() => _busy = false);
              _camera.start();
            },
          ),
    );
  }

  // ── API call ──────────────────────────────────────────────────────────────
  Future<_ValidationResult> _validateWithApi(String qrData) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_apiBase/api/scanner/scan'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'qr_data': qrData}),
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(res.body) as Map<String, dynamic>;

      return _ValidationResult(
        isValid: body['valid'] == true,
        message: body['message'] as String? ?? 'Unknown response.',
        errorCode: body['error_code'] as String?,
      );
    } on Exception catch (e) {
      return _ValidationResult(
        isValid: false,
        message: 'Could not reach the server. Please try again.',
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ── UI ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _dark,
        body: _hasPermission ? _buildScanner() : _buildNoPermission(),
      ),
    );
  }

  Widget _buildScanner() {
    return Stack(
      children: [
        MobileScanner(
          controller: _camera,
          onDetect: _onDetect,
          errorBuilder:
              (_, err, __) => Center(
                child: Text(
                  'Camera error: ${err.errorCode.name}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
        ),
        _ScanFrame(active: !_busy),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _RoundBtn(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () => Navigator.maybePop(context),
                ),
                const Text(
                  'Scan Ticket',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                _RoundBtn(
                  icon:
                      _torchOn
                          ? Icons.flashlight_off_rounded
                          : Icons.flashlight_on_rounded,
                  active: _torchOn,
                  onTap: () {
                    _camera.toggleTorch();
                    setState(() => _torchOn = !_torchOn);
                  },
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 52,
          left: 0,
          right: 0,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _busy ? Colors.white24 : _cyan,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _busy ? 'Validating…' : 'Point camera at a metro QR code',
                style: const TextStyle(color: Colors.white60, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoPermission() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.no_photography_outlined,
              color: Colors.white24,
              size: 60,
            ),
            const SizedBox(height: 24),
            const Text(
              'Camera access needed',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Allow camera permission to scan metro tickets.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: openAppSettings,
              style: FilledButton.styleFrom(
                backgroundColor: _cyan,
                foregroundColor: _dark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Open Settings',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Simple result model ───────────────────────────────────────────────────────
class _ValidationResult {
  final bool isValid;
  final String message;
  final String? errorCode;
  const _ValidationResult({
    required this.isValid,
    required this.message,
    this.errorCode,
  });
}

// ═════════════════════════════════════════════════════════════════════════════
//  Animated scan frame
// ═════════════════════════════════════════════════════════════════════════════

class _ScanFrame extends StatefulWidget {
  final bool active;
  const _ScanFrame({required this.active});

  @override
  State<_ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<_ScanFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);
  late final Animation<double> _line = Tween<double>(
    begin: 0,
    end: 1,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  late final Animation<double> _pulse = Tween<double>(
    begin: 0.97,
    end: 1.03,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final sz = box.maxWidth * 0.72;
        return Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(box.maxWidth, box.maxHeight),
              painter: _DimPainter(sz),
            ),
            AnimatedBuilder(
              animation: _pulse,
              builder:
                  (_, child) => Transform.scale(
                    scale: widget.active ? _pulse.value : 1.0,
                    child: child,
                  ),
              child: SizedBox(
                width: sz,
                height: sz,
                child: CustomPaint(painter: _CornersPainter()),
              ),
            ),
            if (widget.active)
              SizedBox(
                width: sz - 28,
                height: sz - 28,
                child: AnimatedBuilder(
                  animation: _line,
                  builder:
                      (_, __) => Align(
                        alignment: Alignment(0, (_line.value * 2) - 1),
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                const Color(0xFF00E5FF).withOpacity(0.7),
                                const Color(0xFF00E5FF),
                                const Color(0xFF00E5FF).withOpacity(0.7),
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E5FF).withOpacity(0.4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DimPainter extends CustomPainter {
  final double size;
  _DimPainter(this.size);
  @override
  void paint(Canvas canvas, Size s) {
    final full = Path()..addRect(Rect.fromLTWH(0, 0, s.width, s.height));
    final hole =
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(s.width / 2, s.height / 2),
              width: size,
              height: size,
            ),
            const Radius.circular(16),
          ),
        );
    canvas.drawPath(
      Path.combine(PathOperation.difference, full, hole),
      Paint()..color = Colors.black.withOpacity(0.62),
    );
  }

  @override
  bool shouldRepaint(_DimPainter o) => o.size != size;
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    const len = 26.0, r = 13.0;
    final p =
        Paint()
          ..color = const Color(0xFF00E5FF)
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, r + len)
        ..lineTo(0, r)
        ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
        ..lineTo(r + len, 0),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(s.width - r - len, 0)
        ..lineTo(s.width - r, 0)
        ..arcToPoint(Offset(s.width, r), radius: const Radius.circular(r))
        ..lineTo(s.width, r + len),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, s.height - r - len)
        ..lineTo(0, s.height - r)
        ..arcToPoint(
          Offset(r, s.height),
          radius: const Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(r + len, s.height),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(s.width - r - len, s.height)
        ..lineTo(s.width - r, s.height)
        ..arcToPoint(
          Offset(s.width, s.height - r),
          radius: const Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(s.width, s.height - r - len),
      p,
    );
  }

  @override
  bool shouldRepaint(_CornersPainter o) => false;
}

// ═════════════════════════════════════════════════════════════════════════════
//  Result bottom sheet
// ═════════════════════════════════════════════════════════════════════════════

class _ResultSheet extends StatefulWidget {
  final bool isValid;
  final String message;
  final String? errorCode;
  final VoidCallback onScanAgain;
  const _ResultSheet({
    required this.isValid,
    required this.message,
    required this.onScanAgain,
    this.errorCode,
  });
  @override
  State<_ResultSheet> createState() => _ResultSheetState();
}

class _ResultSheetState extends State<_ResultSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  late final Animation<double> _pop = CurvedAnimation(
    parent: _ctrl,
    curve: Curves.elasticOut,
  );

  @override
  void initState() {
    super.initState();
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF00E5FF);
    const red = Color(0xFFFF3D57);
    const dark = Color(0xFF0D1B26);
    final color = widget.isValid ? cyan : red;
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: dark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: color, width: 1.5)),
      ),
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 28),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ScaleTransition(
            scale: _pop,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.1),
                border: Border.all(color: color.withOpacity(0.35), width: 1.5),
              ),
              child: Icon(
                widget.isValid ? Icons.check_rounded : Icons.close_rounded,
                color: color,
                size: 38,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.isValid ? 'Ticket Valid' : 'Invalid Ticket',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 14,
              height: 1.55,
            ),
          ),
          if (widget.errorCode != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: red.withOpacity(0.28)),
              ),
              child: Text(
                'Error: ${widget.errorCode}',
                style: const TextStyle(
                  color: red,
                  fontSize: 12,
                  fontFamily: 'monospace',
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: widget.onScanAgain,
              style: FilledButton.styleFrom(
                backgroundColor: cyan,
                foregroundColor: dark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Scan Another',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
//  Round icon button
// ═════════════════════════════════════════════════════════════════════════════

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  const _RoundBtn({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF00E5FF);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? cyan.withOpacity(0.15) : Colors.black38,
          border: Border.all(
            color: active ? cyan.withOpacity(0.5) : Colors.white24,
          ),
        ),
        child: Icon(icon, color: active ? cyan : Colors.white, size: 20),
      ),
    );
  }
}
