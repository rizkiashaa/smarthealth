import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/dokter.dart';
import '../models/spesialisasi.dart';

class DokterService {
  final SupabaseClient _supabase = Supabase.instance.client;

  final String _tableName = 'dokter';
  final String _bucketName = 'foto-dokter';

  Future<void> tambahDokter({
    required String nama,
    required String alamat,
    required String noTelp,
    String? spesialisasiId,
    Uint8List? gambarBytes,
    String? namaFileAsli,
  }) async {
    String? urlGambar;

    // 1. Upload gambar terlebih dahulu jika ada
    if (gambarBytes != null) {
      urlGambar = await _uploadGambar(
        gambarBytes,
        namaFileAsli ?? 'foto.jpg');
    }

    await _supabase.from(_tableName).insert({
      'nama': nama,
      'alamat': alamat,
      'no_telp': noTelp,
      'gambar': urlGambar,
      'spesialisasi_id': spesialisasiId,
    });
  }

  Future<List<Dokter>> getAllDokter() async {
    final response = await _supabase
        .from(_tableName)
        .select('*, spesialisasi(*)')
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => Dokter.fromJson(item))
        .toList();
  }

  /// Mengambil satu data dokter berdasarkan ID yang tersimpan di QR code.
  ///
  /// `maybeSingle()` mengembalikan `null` apabila ID tersebut sudah tidak ada,
  /// sehingga layar pemindai dapat menampilkan pesan yang sesuai.
  Future<Dokter?> getDokterById(String id) async {
    final response = await _supabase
        .from(_tableName)
        .select('*, spesialisasi(*)')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;

    return Dokter.fromJson(response);
  }

  Future<List<Spesialisasi>> getAllSpesialisasi() async {
    final response = await _supabase
        .from('spesialisasi')
        .select().order('nama_spesialisasi');

    return (response as List)
        .map((item) => Spesialisasi.fromJson(item))
        .toList();
  }

  Future<void> updateDokter({
    required String id,
    required String nama,
    required String alamat,
    required String noTelp,
    String? spesialisasiId,
    Uint8List? gambarBytesBaru,
    String? namaFileAsli,
    String? gambarLama,
  }) async {
    String? urlGambar = gambarLama;
 // Jika user memilih gambar baru
    if (gambarBytesBaru != null) {
      // 1. Upload gambar baru
      urlGambar = await _uploadGambar(
        gambarBytesBaru,
        namaFileAsli ?? 'foto.jpg',
      );

      // 2. Hapus gambar lama setelah gambar baru berhasil di-upload
      if (gambarLama != null && gambarLama.isNotEmpty) {
        await _hapusGambar(gambarLama);
      }
    }

    // 3. Update data dokter
    await _supabase
        .from(_tableName)
        .update({
          'nama': nama,
          'alamat': alamat,
          'no_telp': noTelp,
          'gambar': urlGambar,
          'spesialisasi_id': spesialisasiId,
        })
        .eq('id', id);
  }

  // =============================================
  // DELETE - hapus data dokter + gambar
  // =============================================
  Future<void> hapusDokter(
    String id,
    String? gambarUrl,
  ) async {
    // 1. Hapus data dokter dari database
    await _supabase
        .from(_tableName)
        .delete()
        .eq('id', id);

    // 2. Hapus gambar dari Storage jika ada
    if (gambarUrl != null && gambarUrl.isNotEmpty) {
      await _hapusGambar(gambarUrl);
    }
  }

  // =============================================
  // UPLOAD GAMBAR
  // =============================================
  Future<String> _uploadGambar(
    Uint8List bytes,
    String namaFileAsli,
  ) async {
    // Buat nama file unik
    final namaFile =
        '${DateTime.now().millisecondsSinceEpoch}_$namaFileAsli';

    // Upload file ke Supabase Storage
    await _supabase.storage.from(_bucketName).uploadBinary(
      namaFile,
      bytes,
      fileOptions: const FileOptions(
        upsert: true,
      ),
    );

    // Ambil URL publik dari file yang baru di-upload
    final String publicUrl = _supabase
        .storage
        .from(_bucketName)
        .getPublicUrl(namaFile);

    return publicUrl;
  }

  // =============================================
  // HAPUS GAMBAR DARI SUPABASE STORAGE
  // =============================================
  Future<void> _hapusGambar(String url) async {
    try {
      // Ambil nama/path file dari URL
      final namaFile = url.split('/$_bucketName/').last;

      // Hapus file dari Storage
      await _supabase.storage
          .from(_bucketName)
          .remove([namaFile]);
    } catch (e) {
      // Jika gagal menghapus gambar,
      // jangan sampai proses utama ikut gagal
      print('Gagal hapus gambar lama: $e');
    }
  }
}
