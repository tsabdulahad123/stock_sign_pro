import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../constants/app_colors.dart';
import '../../controllers/audit_controller.dart';
import '../settings/sync_settings_view.dart';

class ScannerView extends StatefulWidget {
  const ScannerView({super.key});

  @override
  State<ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<ScannerView> {
  final AuditController _audit = Get.find<AuditController>();
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final MobileScannerController _camera = MobileScannerController(
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _torchOn = false;
  bool _showSaved = false;
  String _lastSku = '';
  DateTime _lastTime = DateTime.fromMillisecondsSinceEpoch(0);

  void _showSavedMessage() {
    HapticFeedback.mediumImpact();
    setState(() => _showSaved = true);
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _showSaved = false);
    });
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null || value.isEmpty) continue;

      final now = DateTime.now();
      if (value == _lastSku && now.difference(_lastTime).inSeconds < 2) {
        continue;
      }
      _lastSku = value;
      _lastTime = now;

      await _audit.addScan(value);
      if (mounted) _showSavedMessage();
      break;
    }
  }

  Future<void> _addManualSku() async {
    final sku = _skuController.text.trim();
    if (sku.isEmpty) return;
    final name = _nameController.text.trim();
    await _audit.addScan(sku, name: name.isEmpty ? null : name);
    _skuController.clear();
    _nameController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    if (mounted) _showSavedMessage();
  }

  Future<void> _toggleTorch() async {
    try {
      await _camera.toggleTorch();
      setState(() => _torchOn = !_torchOn);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Torch not available on this device')),
      );
    }
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.black,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  MobileScanner(
                    controller: _camera,
                    onDetect: _onDetect,
                    errorBuilder: (context, error, child) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          error.errorCode ==
                                  MobileScannerErrorCode.permissionDenied
                              ? 'Camera permission denied.\nAllow camera access in phone Settings, or use Manual SKU input below.'
                              : 'Camera not available.\nUse Manual SKU input below.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Container(
                      width: 240,
                      height: 110,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Container(height: 2, color: Colors.red),
                    ),
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon:
                                  const Icon(Icons.close, color: Colors.white),
                              onPressed: () => Get.back(),
                            ),
                            IconButton(
                              icon: Icon(
                                _torchOn ? Icons.flash_on : Icons.flash_off,
                                color: Colors.white,
                              ),
                              onPressed: _toggleTorch,
                            ),
                            IconButton(
                              icon: const Icon(Icons.cloud_sync,
                                  color: Colors.white),
                              onPressed: () =>
                                  Get.to(() => const SyncSettingsView()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_showSaved)
                    Positioned(
                      bottom: 24,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.green,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'SAVED LOCALLY',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: AppColors.navy,
            padding: const EdgeInsets.all(6),
            child: const Text(
              'MANUAL SKU INPUT',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Product Name (optional)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _skuController,
                          onSubmitted: (_) => _addManualSku(),
                          decoration: const InputDecoration(
                            hintText: 'Enter SKU / Barcode',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 14),
                        ),
                        onPressed: _addManualSku,
                        child: const Text('ADD'),
                      ),
                    ],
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
