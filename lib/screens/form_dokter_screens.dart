import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/spesialisasi.dart';
import '../models/dokter.dart';
import '../services/dokter_service.dart';

class FormDokterScreen extends StatefulWidget {
  final Dokter? dokter; // null = mode add, ada isinya = mode edit

  const FormDokterScreen({
    super.key,
    this.dokter,
  });

  @override
  State<FormDokterScreen> createState() => _FormDokterScreenState();
}

class _FormDokterScreenState extends State<FormDokterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  final _noTelpController = TextEditingController();

  final DokterService _service = DokterService();
  final ImagePicker _imagePicker = ImagePicker();

  // Bytes gambar yang baru dipilih
  // Belum di-upload ke Supabase
  Uint8List? _gambarBaruBytes;

  String? _namaFileAsli;

  bool _isLoading = false;
  bool _isLoadingSpesialisasi = true;

  List<Spesialisasi> _daftarSpesialisasi = [];
  String? _spesialisasiIdTerpilih;

  bool get _isEdit => widget.dokter != null;

  @override
  void initState() {
    super.initState();

    if (_isEdit) {
      _namaController.text = widget.dokter!.nama;
      _alamatController.text = widget.dokter!.alamat;
      _noTelpController.text = widget.dokter!.noTelp;
      _spesialisasiIdTerpilih = widget.dokter!.spesialisasiId;
    }

    _muatSpesialisasi();
  }

  // Memuat data spesialisasi
  Future<void> _muatSpesialisasi() async {
    final daftar = await _service.getAllSpesialisasi();

    if (!mounted) return;

    setState(() {
      _daftarSpesialisasi = daftar;
      _isLoadingSpesialisasi = false;
    });
  }

  // Memilih gambar dari galeri
  Future<void> _pilihGambar() async {
    final XFile? file = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (file != null) {
      final bytes = await file.readAsBytes();

      setState(() {
        _gambarBaruBytes = bytes;
        _namaFileAsli = file.name;
      });
    }
  }

  // Menyimpan data warga
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isEdit) {
        await _service.updateDokter(
          id: widget.dokter!.id!,
          nama: _namaController.text,
          alamat: _alamatController.text,
          noTelp: _noTelpController.text,
          spesialisasiId: _spesialisasiIdTerpilih,
          gambarBytesBaru: _gambarBaruBytes,
          namaFileAsli: _namaFileAsli,
          gambarLama: widget.dokter!.gambar,
        );
      } else {
        await _service.tambahDokter(
          nama: _namaController.text,
          alamat: _alamatController.text,
          noTelp: _noTelpController.text,
          spesialisasiId: _spesialisasiIdTerpilih,
          gambarBytes: _gambarBaruBytes,
          namaFileAsli: _namaFileAsli,
        );
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _noTelpController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: Color(0xFFE4ECEA)),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F8),
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Dokter' : 'Tambah Dokter',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFF1F8A70),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1F8A70), Color(0xFF2EB59F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1F8A70).withOpacity(0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Form Data Dokter',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isEdit ? 'Perbarui profil dokter' : 'Tambahkan dokter baru',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.medical_services_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Foto dokter',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2D2A),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pilihGambar,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFD8EAE7),
                      width: 1.5,
                    ),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: _gambarBaruBytes != null
                        ? Image.memory(
                            _gambarBaruBytes!,
                            fit: BoxFit.cover,
                          )
                        : (_isEdit && widget.dokter!.gambar != null)
                            ? Image.network(
                                widget.dokter!.gambar!,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: const Color(0xFFEAF7F4),
                                child: const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add_a_photo_rounded,
                                        size: 42,
                                        color: Color(0xFF1F8A70),
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Ketuk untuk pilih foto',
                                        style: TextStyle(
                                          color: Color(0xFF1F8A70),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Informasi pribadi',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2D2A),
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  labelText: 'Nama lengkap',
                  hintText: 'Masukkan nama dokter',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF1F8A70)),
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFF1F8A70), width: 1.5),
                  ),
                  errorBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Colors.red, width: 1.2),
                  ),
                  focusedErrorBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _alamatController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Alamat',
                  hintText: 'Masukkan alamat lengkap',
                  filled: true,
                  fillColor: Colors.white,
                  alignLabelWithHint: true,
                  prefixIcon: const Icon(Icons.location_on_outlined, color: Color(0xFF1F8A70)),
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFF1F8A70), width: 1.5),
                  ),
                  errorBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Colors.red, width: 1.2),
                  ),
                  focusedErrorBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Alamat wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _noTelpController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'No. Telepon',
                  hintText: 'Masukkan nomor telepon',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF1F8A70)),
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFF1F8A70), width: 1.5),
                  ),
                  errorBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Colors.red, width: 1.2),
                  ),
                  focusedErrorBorder: inputBorder.copyWith(
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'No. telepon wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              _isLoadingSpesialisasi
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : DropdownButtonFormField<String>(
                      value: _spesialisasiIdTerpilih,
                      decoration: InputDecoration(
                        labelText: 'Spesialisasi',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.medical_information_outlined, color: Color(0xFF1F8A70)),
                        border: inputBorder,
                        enabledBorder: inputBorder,
                        focusedBorder: inputBorder.copyWith(
                          borderSide: const BorderSide(color: Color(0xFF1F8A70), width: 1.5),
                        ),
                        errorBorder: inputBorder.copyWith(
                          borderSide: const BorderSide(color: Colors.red, width: 1.2),
                        ),
                        focusedErrorBorder: inputBorder.copyWith(
                          borderSide: const BorderSide(color: Colors.red, width: 1.5),
                        ),
                      ),
                      items: _daftarSpesialisasi.map((spesialisasi) {
                        return DropdownMenuItem<String>(
                          value: spesialisasi.id,
                          child: Text(spesialisasi.namaSpesialisasi),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _spesialisasiIdTerpilih = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Spesialisasi wajib dipilih';
                        }

                        return null;
                      },
                    ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F8A70),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEdit ? 'Simpan Perubahan' : 'Simpan Dokter',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}