import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/dokter.dart';
import '../services/dokter_service.dart';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  final MobileScannerController _controller = MobileScannerController();
  final DokterService _dokterService = DokterService();

  bool _sudahDiproses = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_sudahDiproses) return;

    if (capture.barcodes.isEmpty) return;

    final barcode = capture.barcodes.first;
    final rawValue = barcode.rawValue;

    if (rawValue == null || rawValue.isEmpty) return;

    final dokterId = Dokter.parseQrString(rawValue);

    setState(() {
      _sudahDiproses = true;
    });

    await _controller.stop();

    if (dokterId == null) {
      _tampilkanTidakDikenali(rawValue);
      return;
    }

    _tampilkanLoading();

    try {
      final dokter = await _dokterService.getDokterById(dokterId);

      if (!mounted) return;

      Navigator.pop(context);

      if (dokter == null) {
        _tampilkanTidakDitemukan();
      } else {
        _tampilkanHasil(dokter);
      }
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context);
      _tampilkanError(e.toString());
    }
  }

  void _tampilkanLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircularProgressIndicator(
                  color: Color(0xFF1F8A70),
                  strokeWidth: 3,
                ),
                SizedBox(height: 18),
                Text(
                  'Mengambil data dari Supabase...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF46615E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _tampilkanHasil(Dokter dokter) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          insetPadding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 330,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 26,
                      horizontal: 20,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1F8A70),
                          Color(0xFF2EB59F),
                        ],
                      ),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.22),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: dokter.gambar != null && dokter.gambar!.isNotEmpty
                                ? Image.network(
                                    dokter.gambar!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _fotoKosong();
                                    },
                                  )
                                : _fotoKosong(),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          dokter.nama,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Data Terverifikasi',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: Column(
                      children: [
                        _baris(Icons.home_rounded, 'Alamat', dokter.alamat),
                        const Divider(height: 20, color: Color(0xFFE7EFEE)),
                        _baris(Icons.call_rounded, 'No. Telepon', dokter.noTelp),
                        const Divider(height: 20, color: Color(0xFFE7EFEE)),
                        _baris(Icons.local_hospital_rounded, 'Spesialisasi',
                            dokter.spesialisasi?.namaSpesialisasi ?? '-'),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(dialogContext);

                              setState(() {
                                _sudahDiproses = false;
                              });

                              _controller.start();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1F8A70),
                              side: const BorderSide(color: Color(0xFF1F8A70), width: 1.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                            label: const Text('Scan Lagi'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF1F8A70),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Selesai'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _fotoKosong() {
    return Container(
      color: Colors.white,
      child: const Icon(
        Icons.person,
        size: 48,
        color: Color(0xFF4A90D9),
      ),
    );
  }

  void _tampilkanTidakDitemukan() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Row(
            children: [
              Icon(Icons.search_off_rounded, color: Color(0xFF1F8A70)),
              SizedBox(width: 8),
              Expanded(child: Text('Data Tidak Ditemukan')),
            ],
          ),
          content: const Text(
            'ID pada QR ini valid, tetapi datanya sudah tidak ada di Supabase (mungkin sudah dihapus).',
          ),
          actions: [
            _tombolScanLagi(ctx),
          ],
        );
      },
    );
  }

  void _tampilkanTidakDikenali(String rawValue) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFF0A62A)),
              SizedBox(width: 8),
              Expanded(child: Text('QR Tidak Dikenali')),
            ],
          ),
          content: Text(
            'QR ini bukan berasal dari aplikasi Smart Health.\n\nIsi mentah:\n$rawValue',
          ),
          actions: [
            _tombolScanLagi(ctx),
          ],
        );
      },
    );
  }

  void _tampilkanError(String pesan) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Row(
            children: [
              Icon(Icons.error_outline_rounded, color: Colors.red),
              SizedBox(width: 8),
              Expanded(child: Text('Terjadi Kesalahan')),
            ],
          ),
          content: Text(
            'Gagal mengambil data:\n$pesan',
          ),
          actions: [
            _tombolScanLagi(ctx),
          ],
        );
      },
    );
  }

  Widget _tombolScanLagi(BuildContext ctx) {
    return TextButton(
      onPressed: () {
        Navigator.pop(ctx);

        setState(() {
          _sudahDiproses = false;
        });

        _controller.start();
      },
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF1F8A70),
      ),
      child: const Text('Scan Lagi'),
    );
  }

  Widget _baris(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1F8A70).withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFF1F8A70),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1B2B2A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sudutBidik({
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) {
    final adaAtas = top != null;
    final adaBawah = bottom != null;
    final adaKiri = left != null;
    final adaKanan = right != null;

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border(
            top: adaAtas
                ? const BorderSide(
                    color: Color(0xFF4A90D9),
                    width: 4,
                  )
                : BorderSide.none,
            bottom: adaBawah
                ? const BorderSide(
                    color: Color(0xFF4A90D9),
                    width: 4,
                  )
                : BorderSide.none,
            left: adaKiri
                ? const BorderSide(
                    color: Color(0xFF4A90D9),
                    width: 4,
                  )
                : BorderSide.none,
            right: adaKanan
                ? const BorderSide(
                    color: Color(0xFF4A90D9),
                    width: 4,
                  )
                : BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: const Color(0xFF1F8A70),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.flash_on_rounded),
              onPressed: () {
                _controller.toggleTorch();
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.35),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withOpacity(0.9),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.12),
                    blurRadius: 14,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  _sudutBidik(top: 0, left: 0),
                  _sudutBidik(top: 0, right: 0),
                  _sudutBidik(bottom: 0, left: 0),
                  _sudutBidik(bottom: 0, right: 0),
                ],
              ),
            ),
          ),
          Positioned(
            top: 90,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Arahkan kamera ke QR Code dokter',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 34,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.center_focus_strong_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Pastikan QR berada dalam bingkai',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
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