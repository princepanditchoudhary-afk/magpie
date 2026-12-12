import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

String? cleanScanned(String raw) {
  var s = raw.trim();
  if (s.isEmpty || s.length > 200) return null;
  final m = RegExp(r'^[A-Za-z][A-Za-z0-9+.\-]{1,14}:').firstMatch(s);
  if (m != null) s = s.substring(m.end);
  while (s.startsWith('/')) {
    s = s.substring(1);
  }
  final cut = s.indexOf(RegExp(r'[?@/]'));
  if (cut >= 0) s = s.substring(0, cut);
  s = s.trim();
  if (s.isEmpty || s.contains(RegExp(r'\s'))) return null;
  return s;
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController _c = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );
  bool _done = false;
  bool _torch = false;
  String? _msg;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture cap) {
    if (_done) return;
    for (final b in cap.barcodes) {
      final raw = b.rawValue;
      if (raw == null) continue;
      final a = cleanScanned(raw);
      if (a == null) {
        if (mounted) setState(() => _msg = 'This QR is not a wallet address');
        return;
      }
      _done = true;
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop(a);
      return;
    }
  }

  Future<void> _pickGallery() async {
    if (_done) return;
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (x == null) return;
      final cap = await _c.analyzeImage(x.path);
      if (cap == null || cap.barcodes.isEmpty) {
        if (mounted) setState(() => _msg = 'No QR code found in this photo');
        return;
      }
      _onDetect(cap);
    } catch (_) {
      if (mounted) setState(() => _msg = 'Could not read this photo');
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _c.toggleTorch();
      if (mounted) setState(() => _torch = !_torch);
    } catch (_) {}
  }

  Widget _err(bool denied) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.no_photography_rounded,
                color: Colors.white, size: 56),
            const SizedBox(height: 16),
            Text(
                denied
                    ? 'Camera is off for VORTX. Turn it on in phone Settings > Apps > VORTX > Permissions.'
                    : 'Camera could not start.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(
          child: MobileScanner(
            controller: _c,
            onDetect: _onDetect,
            errorBuilder: (context, error, [child]) => _err(
                error.errorCode == MobileScannerErrorCode.permissionDenied),
          ),
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xB3FFFFFF), width: 2.5),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 28),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Row(children: [
                IconButton(
                  icon: const Icon(Icons.photo_library_rounded,
                      color: Colors.white, size: 28),
                  onPressed: _pickGallery,
                ),
                IconButton(
                  icon: Icon(
                      _torch ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                      color: Colors.white,
                      size: 28),
                  onPressed: _toggleTorch,
                ),
              ]),
            ]),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 56,
          child: Text(_msg ?? 'Point the camera at a QR code',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16,
                  color: _msg == null
                      ? Colors.white
                      : const Color(0xFFFF453A))),
        ),
      ]),
    );
  }
}
