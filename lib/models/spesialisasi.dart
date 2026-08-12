class Spesialisasi {
  final String id;
  final String namaSpesialisasi;

  Spesialisasi({required this.id, required this.namaSpesialisasi});

  factory Spesialisasi.fromJson(Map<String, dynamic> json) {
    return Spesialisasi(
      id: json['id'] as String,
      namaSpesialisasi: json['nama_spesialisasi'] as String,
    );
  }
}