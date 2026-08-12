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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Dokter' : 'Tambah Dokter',
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // =========================================================
              // PREVIEW GAMBAR
              // =========================================================
              GestureDetector(
                onTap: _pilihGambar,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[200],
                  ),
                  child: _gambarBaruBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _gambarBaruBytes!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : (_isEdit && widget.dokter!.gambar != null)
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                widget.dokter!.gambar!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_a_photo,
                                    size: 40,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Ketuk Untuk Pilih Gambar',
                                  ),
                                ],
                              ),
                            ),
                ),
              ),

              const SizedBox(height: 20),

              // =========================================================
              // NAMA
              // =========================================================
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              // =========================================================
              // ALAMAT
              // =========================================================
              TextFormField(
                controller: _alamatController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Alamat wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // =========================================================
              // NO TELEPON
              // =========================================================
              TextFormField(
                controller: _noTelpController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'No. Telepon',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'No. telepon wajib diisi';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // =========================================================
              // DROPDOWN SPESIALISASI
              // =========================================================
              _isLoadingSpesialisasi
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : DropdownButtonFormField<String>(
                      value: _spesialisasiIdTerpilih,
                      decoration: const InputDecoration(
                        labelText: 'Spesialisasi',
                        border: OutlineInputBorder(),
                      ),
                      items: _daftarSpesialisasi.map((spesialisasi) {
                        return DropdownMenuItem<String>(
                          value: spesialisasi.id,
                          child: Text(
                            spesialisasi.namaSpesialisasi,
                          ),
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

              const SizedBox(height: 24),

              // =========================================================
              // TOMBOL SIMPAN
              // =========================================================
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _simpan,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          _isEdit
                              ? 'Simpan Perubahan'
                              : 'Simpan',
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