import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'result_screen.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});
  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final _ctrl = MobileScannerController();
  bool _scanned = false;
  bool _flash = false;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null) return;
    _scanned = true;
    _ctrl.stop();
    // بترسل الـ raw value للـ API وعلى حسب الرد بتوجه للشاشة
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ResultScreen(type: ResultType.success)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(controller: _ctrl, onDetect: _onDetect),

          // Dim overlay
          ColorFiltered(
            colorFilter: const ColorFilter.mode(Colors.black54, BlendMode.srcOut),
            child: Stack(
              children: [
                Container(color: Colors.transparent),
                Center(
                  child: Container(
                    width: 230, height: 230,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Gold corners
          Center(child: SizedBox(
            width: 232, height: 232,
            child: Stack(children: [
              _Corner(top: true,  left: true),
              _Corner(top: true,  left: false),
              _Corner(top: false, left: true),
              _Corner(top: false, left: false),
            ]),
          )),

          // Top bar
          SafeArea(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Flash
                    _BarBtn(
                      onTap: () {
                        _ctrl.toggleTorch();
                        setState(() => _flash = !_flash);
                      },
                      child: Icon(
                        _flash ? Icons.flash_on : Icons.flash_off,
                        color: _flash ? AppColors.gold : AppColors.white,
                        size: 20,
                      ),
                    ),
                    Text('امسح رمز الحضور',
                        style: AppText.cairo(size: 16,
                            weight: FontWeight.w700, color: AppColors.white)),
                    // Back
                    _BarBtn(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_forward_ios,
                          color: AppColors.white, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom text
          Positioned(
            bottom: 60, left: 32, right: 32,
            child: Text(
              'وجّه الكاميرا نحو رمز QR الخاص بالمحاضرة',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppText.cairo(size: 13, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final bool top, left;
  const _Corner({required this.top, required this.left});
  @override
  Widget build(BuildContext context) => Positioned(
        top: top ? 0 : null, bottom: top ? null : 0,
        left: left ? 0 : null, right: left ? null : 0,
        child: Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            border: Border(
              top: top ? const BorderSide(color: AppColors.gold, width: 3) : BorderSide.none,
              bottom: top ? BorderSide.none : const BorderSide(color: AppColors.gold, width: 3),
              left: left ? const BorderSide(color: AppColors.gold, width: 3) : BorderSide.none,
              right: left ? BorderSide.none : const BorderSide(color: AppColors.gold, width: 3),
            ),
            borderRadius: BorderRadius.only(
              topLeft:     (top && left)  ? const Radius.circular(6) : Radius.zero,
              topRight:    (top && !left) ? const Radius.circular(6) : Radius.zero,
              bottomLeft:  (!top && left) ? const Radius.circular(6) : Radius.zero,
              bottomRight: (!top && !left)? const Radius.circular(6) : Radius.zero,
            ),
          ),
        ),
      );
}

class _BarBtn extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const _BarBtn({required this.onTap, required this.child});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: Colors.white12,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      );
}