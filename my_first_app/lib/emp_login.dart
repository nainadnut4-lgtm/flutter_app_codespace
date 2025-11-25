import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// หน้าล็อกอินด้วย QR / Barcode
class LoginScanPage extends StatefulWidget {
  const LoginScanPage({super.key});

  @override
  State<LoginScanPage> createState() => _LoginScanPageState();
}

class _LoginScanPageState extends State<LoginScanPage> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  String? _scannedCode;
  final TextEditingController _manualCtrl = TextEditingController();

  bool _isScanning = true;   // ให้เริ่มแบบ "กำลังสแกน"
  bool _handling = false;    // กัน onDetect รัว ๆ

  @override
  void initState() {
    super.initState();
    debugPrint("emp_login.dart initState()");
    // ❌ ไม่เรียก start() ตรงนี้แล้ว ปล่อยให้ MobileScanner จัดการตอน build
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (!_isScanning) return;      // ถ้ากำลังหยุด ไม่ต้องอ่าน
    if (_handling) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final value = barcodes.first.rawValue ?? "";
    if (value.isEmpty) return;

    _handling = true;
    debugPrint("✅ detected: $value");

    setState(() {
      _scannedCode = value;
      _manualCtrl.text = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('สแกนสำเร็จ: $value')),
    );

    await Future.delayed(const Duration(milliseconds: 800));
    _handling = false;
  }

  Future<void> _toggleScan() async {
    if (_isScanning) {
      debugPrint("🔴 stop scanning");
      try {
        await _scannerController.stop();
      } catch (e) {
        debugPrint("stop() error: $e");
      }
      setState(() => _isScanning = false);
    } else {
      debugPrint("🟢 start scanning");
      try {
        await _scannerController.start();
      } catch (e) {
        debugPrint("start() error: $e");
      }
      setState(() => _isScanning = true);
    }
  }

  void _onLogin() {
    final code = _manualCtrl.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาสแกนหรือกรอกรหัสก่อน')),
      );
      return;
    }

    debugPrint("🔐 Login with: $code");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('กำลังเข้าสู่ระบบด้วยรหัส: $code')),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("🧩 build() | _isScanning=$_isScanning  _scannedCode=$_scannedCode");

    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              cs.primary.withOpacity(0.08),
              cs.secondary.withOpacity(0.12),
              cs.surfaceVariant.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 520,
              maxHeight: 680,
            ),
            child: Card(
              elevation: 18,
              shadowColor: cs.primary.withOpacity(0.35),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),

                // ✅ กันล้นด้วย scroll
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_scanner_rounded,
                              size: 36, color: cs.primary),
                          const SizedBox(width: 12),
                          Text(
                            'Login by QR / Barcode',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'สแกน QR / Barcode เพื่อเข้าระบบ\nหรือกรอกรหัสด้วยตนเอง',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurface.withOpacity(0.7),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ========== กล่องกล้อง ==========
                      AspectRatio(
                        aspectRatio: 1.0,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: cs.primary.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                MobileScanner(
                                  controller: _scannerController,
                                  fit: BoxFit.cover,
                                  onDetect: _onDetect,
                                  errorBuilder: (context, error) {
                                    debugPrint("❌ MobileScanner error: $error");
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Text(
                                          'ไม่สามารถใช้งานกล้องได้\n$error',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.redAccent,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                if (!_isScanning)
                                  Container(
                                    color: Colors.black.withOpacity(0.5),
                                    alignment: Alignment.center,
                                    child: Text(
                                      'หยุดสแกนชั่วคราว',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                // กรอบ scan
                                IgnorePointer(
                                  child: Padding(
                                    padding: const EdgeInsets.all(32.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.9),
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'ผลการสแกนล่าสุด:',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceVariant.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _scannedCode ?? '- ยังไม่มีข้อมูล -',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurface.withOpacity(0.85),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _manualCtrl,
                        decoration: InputDecoration(
                          labelText: 'กรอกรหัสด้วยตนเอง',
                          hintText: 'เช่น JOB-123456 หรือรหัสพนักงาน',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          prefixIcon: const Icon(Icons.badge_rounded),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _toggleScan,
                              icon: Icon(
                                _isScanning
                                    ? Icons.stop_circle_outlined
                                    : Icons.qr_code_scanner_rounded,
                              ),
                              label: Text(
                                _isScanning ? 'หยุดสแกน' : 'เริ่มสแกน',
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _onLogin,
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('เข้าสู่ระบบ'),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (kIsWeb) ...[
                        const SizedBox(height: 8),
                        Text(
                          'ถ้าไม่เห็นภาพกล้อง ให้เช็คว่า Browser อนุญาตใช้งานกล้องแล้ว',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
