import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/dokter.dart';

class QrCodeScreen extends StatelessWidget {
  final Dokter dokter;

  const QrCodeScreen({
    super.key,
    required this.dokter,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('QR Code - ${dokter.nama}'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // QR Code
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: dokter.toQrString(),
                  version: QrVersions.auto,
                  size: 260,
                  backgroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              // Nama dokter
              Text(
                dokter.nama,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              // Informasi dokter
              Text(
                '${dokter.alamat}\n'
                '${dokter.noTelp} • '
                '${dokter.spesialisasi?.namaSpesialisasi ?? "-"}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 16),

              // Petunjuk
              const Text(
                'Scan QR ini lewat menu "Scan QR" untuk\n'
                'membaca data tanpa perlu buka aplikasi ini',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}