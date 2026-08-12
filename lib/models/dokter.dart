import 'dart:convert';

import 'spesialisasi.dart';

class Dokter {
  final String? id;
  final String nama;
  final String alamat;
  final String noTelp;
  final String? gambar;
  final String? spesialisasiId;
  final Spesialisasi? spesialisasi;

  Dokter({
    this.id,
    required this.nama,
    required this.alamat,
    required this.noTelp,
    this.gambar,
    this.spesialisasiId,
    this.spesialisasi,
  });

  // Konversi dari JSON ke object Dokter
  factory Dokter.fromJson(Map<String, dynamic> json) {
    return Dokter(
      id: json['id'] as String?,
      nama: json['nama'] as String,
      alamat: json['alamat'] as String,
      noTelp: json['no_telp'] as String,
      gambar: json['gambar'] as String?,
      spesialisasiId: json['spesialisasi_id'] as String?,

      // 'spesialisasi' muncul kalau query menggunakan:
      // select('*, spesialisasi(*)')
      spesialisasi: json['spesialisasi'] != null
          ? Spesialisasi.fromJson(
              json['spesialisasi'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  // Konversi object Dokter ke JSON
  // Digunakan untuk insert/update ke Supabase
  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'alamat': alamat,
      'no_telp': noTelp,
      'gambar': gambar,
      'spesialisasi_id': spesialisasiId,
    };
  }

  // Mengubah data dokter menjadi string QR
  String toQrString() {
    return jsonEncode({
      'dokter_id': id,
    });
  }

  // Membaca QR dan mengambil dokter_id
  static String? parseQrString(String rawValue) {
    try {
      final data = jsonDecode(rawValue);

      if (data is Map<String, dynamic> && data['dokter_id'] != null) {
        return data['dokter_id'] as String;
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}