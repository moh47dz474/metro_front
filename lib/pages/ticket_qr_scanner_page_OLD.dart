// lib/screens/qr_scanner_screen.dart
//
// ─────────────────────────────────────────────────────────────────────────────
//  Metro QR Scanner — Self-contained frontend
//
//  ✅ No extra imports needed from this project
//  ✅ Just add to pubspec.yaml:
//       mobile_scanner: ^5.2.3
//       permission_handler: ^11.3.1
//  Then run: flutter pub get
//
//  🔌 To connect your Laravel backend later, find the comment:
//     "// 🔌 CONNECT LARAVEL BACKEND HERE"
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

// ═════════════════════════════════════════════════════════════════════════════
//  ENTRY POINT — Navigate to this from anywhere in your metro app:
//
//  Navigator.push(context,
//    MaterialPageRoute(builder: (_) => const QRScannerScreen()));
// ═════════════════════════════════════════════════════════════════════════════

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    formats: [BarcodeFormat.qrCode],
  );

  bool _isTorchOn = false;
  bool _isProcessing = false;
  bool _hasCameraPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _controller.stop();
    } else if (state == AppLifecycleState.resumed) {
      _controller.start();
    }
  }

  Future<void> _requestPermission() async {
    final status = await Permission.camera.request();
    if (mounted) {
      setState(() => _hasCameraPermission = status.isGranted);
    }
  }

  // ── Scan detected ────────────────────────────────────────────────────────────
  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    _isProcessing = true;
    await _controller.stop();
    HapticFeedback.mediumImpact();

    final rawValue = barcode!.rawValue!;

    // ─────────────────────────────────────────────────────────────────────────
    // 🔌 CONNECT LARAVEL BACKEND HERE
    //
    // Replace the mock below with a real API call, e.g.:
    //
    //   final response = await http.post(
    //     Uri.parse('https://your-metro-api.com/api/tickets/validate'),
    //     headers: {'Content-Type': 'application/json'},
    //     body: jsonEncode({'qr_data': rawValue}),
    //   );
    //   final json = jsonDecode(response.body);
    //   final isValid = json['valid'] == true;
    //   final message = json['message'] ?? '';
    //   final errorCode = json['error_code'];
    //
    // ─────────────────────────────────────────────────────────────────────────

    // MOCK validation (remove when backend is ready)
    await Future.delayed(const Duration(milliseconds: 500));
    final isValid = rawValue.startsWith('METRO|');
    final message =
        isValid
            ? 'Ticket verified successfully.'
            : 'This QR code was not issued by the metro system.';
    const errorCode = 'INVALID_FORMAT'; // only shown on error

    // ─────────────────────────────────────────────────────────────────────────

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      builder:
          (_) => _ResultSheet(
            isValid: isValid,
            rawData: rawValue,
            message: message,
            errorCode: isValid ? null : errorCode,
            onScanAgain: () {
              Navigator.pop(context);
              setState(() => _isProcessing = false);
              _controller.start();
            },
          ),
    );
  }

  void _toggleTorch() {
    _controller.toggleTorch();
    setState(() => _isTorchOn = !_isTorchOn);
  }

  // ── Build ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: _hasCameraPermission ? _buildScanner() : _buildPermissionView(),
      ),
    );
  }

  Widget _buildScanner() {
    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          errorBuilder:
              (context, error, child) => Center(
                child: Text(
                  'Camera error: ${error.errorCode.name}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
        ),
        _ScanOverlay(isScanning: !_isProcessing),
        _buildTopBar(),
        _buildBottomHint(),
      ],
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _IconBtn(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const Text(
              'Scan Ticket',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            _IconBtn(
              icon:
                  _isTorchOn
                      ? Icons.flashlight_off_rounded
                      : Icons.flashlight_on_rounded,
              onTap: _toggleTorch,
              isActive: _isTorchOn,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomHint() {
    return Positioned(
      bottom: 48,
      left: 0,
      right: 0,
      child: Column(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF00E5FF),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _isProcessing
                ? 'Validating ticket…'
                : 'Point camera at a metro QR code',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.camera_alt_outlined,
              color: Colors.white38,
              size: 56,
            ),
            const SizedBox(height: 20),
            const Text(
              'Camera Permission Required',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Please allow camera access to scan QR codes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: openAppSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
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

// ═════════════════════════════════════════════════════════════════════════════
//  SCAN OVERLAY — animated frame + scan line
// ═════════════════════════════════════════════════════════════════════════════

class _ScanOverlay extends StatefulWidget {
  final bool isScanning;
  const _ScanOverlay({required this.isScanning});

  @override
  State<_ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends State<_ScanOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _line;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _line = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _pulse = Tween<double>(
      begin: 0.97,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth * 0.72;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Darkened surround
            CustomPaint(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: _DimPainter(cutoutSize: size),
            ),
            // Corner brackets
            AnimatedBuilder(
              animation: _pulse,
              builder:
                  (_, child) => Transform.scale(
                    scale: widget.isScanning ? _pulse.value : 1.0,
                    child: child,
                  ),
              child: SizedBox(
                width: size,
                height: size,
                child: CustomPaint(painter: _CornerPainter()),
              ),
            ),
            // Scan line
            if (widget.isScanning)
              SizedBox(
                width: size - 32,
                height: size - 32,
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
                                const Color(0xFF00E5FF).withOpacity(0.8),
                                const Color(0xFF00E5FF),
                                const Color(0xFF00E5FF).withOpacity(0.8),
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E5FF).withOpacity(0.5),
                                blurRadius: 8,
                                spreadRadius: 2,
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
  final double cutoutSize;
  _DimPainter({required this.cutoutSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.62);
    final cutout = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: cutoutSize,
        height: cutoutSize,
      ),
      const Radius.circular(16),
    );
    final full = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final hole = Path()..addRRect(cutout);
    canvas.drawPath(Path.combine(PathOperation.difference, full, hole), paint);
  }

  @override
  bool shouldRepaint(_DimPainter old) => old.cutoutSize != cutoutSize;
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const len = 28.0;
    const r = 14.0;
    final p =
        Paint()
          ..color = const Color(0xFF00E5FF)
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, r + len)
        ..lineTo(0, r)
        ..arcToPoint(Offset(r, 0), radius: const Radius.circular(r))
        ..lineTo(r + len, 0),
      p,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - r - len, 0)
        ..lineTo(size.width - r, 0)
        ..arcToPoint(Offset(size.width, r), radius: const Radius.circular(r))
        ..lineTo(size.width, r + len),
      p,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - r - len)
        ..lineTo(0, size.height - r)
        ..arcToPoint(
          Offset(r, size.height),
          radius: const Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(r + len, size.height),
      p,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - r - len, size.height)
        ..lineTo(size.width - r, size.height)
        ..arcToPoint(
          Offset(size.width, size.height - r),
          radius: const Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(size.width, size.height - r - len),
      p,
    );
  }

  @override
  bool shouldRepaint(_CornerPainter old) => false;
}

// ═════════════════════════════════════════════════════════════════════════════
//  RESULT BOTTOM SHEET
// ═════════════════════════════════════════════════════════════════════════════

class _ResultSheet extends StatefulWidget {
  final bool isValid;
  final String rawData;
  final String message;
  final String? errorCode;
  final VoidCallback onScanAgain;

  const _ResultSheet({
    required this.isValid,
    required this.rawData,
    required this.message,
    required this.onScanAgain,
    this.errorCode,
  });

  @override
  State<_ResultSheet> createState() => _ResultSheetState();
}

class _ResultSheetState extends State<_ResultSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.isValid ? const Color(0xFF00E5FF) : const Color(0xFFFF3D57);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F1923),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: color, width: 1.5)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Icon
          ScaleTransition(
            scale: _scale,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.12),
                border: Border.all(color: color.withOpacity(0.4), width: 1.5),
              ),
              child: Icon(
                widget.isValid ? Icons.check_rounded : Icons.close_rounded,
                color: color,
                size: 36,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            widget.isValid ? 'Ticket Valid' : 'Invalid Ticket',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),

          // Error code badge
          if (!widget.isValid && widget.errorCode != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF3D57).withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFFF3D57).withOpacity(0.3),
                ),
              ),
              child: Text(
                'Error: ${widget.errorCode}',
                style: const TextStyle(
                  color: Color(0xFFFF3D57),
                  fontSize: 12,
                  fontFamily: 'monospace',
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: widget.onScanAgain,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: const Color(0xFF0F1923),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Scan Another',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: 0.4,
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
//  SHARED ICON BUTTON
// ═════════════════════════════════════════════════════════════════════════════

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              isActive
                  ? const Color(0xFF00E5FF).withOpacity(0.2)
                  : Colors.black38,
          border: Border.all(
            color:
                isActive
                    ? const Color(0xFF00E5FF).withOpacity(0.6)
                    : Colors.white24,
          ),
        ),
        child: Icon(
          icon,
          color: isActive ? const Color(0xFF00E5FF) : Colors.white,
          size: 20,
        ),
      ),
    );
  }
}
