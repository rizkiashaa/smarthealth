import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/dokter.dart';
import '../services/dokter_service.dart';
import 'form_dokter_screens.dart';
import 'qr_code_screen.dart';
import 'scan_qr_screen.dart';

class ListDokterScreen extends StatefulWidget {
  const ListDokterScreen({super.key});

  @override
  State<ListDokterScreen> createState() => _ListDokterScreenState();
}

class _ListDokterScreenState extends State<ListDokterScreen> {
  final DokterService _service = DokterService();
  late Future<List<Dokter>> _futureDokter;

  @override
  void initState() {
    super.initState();
    _futureDokter = _service.getAllDokter();
  }

  Future<void> _muatData() async {
    setState(() {
      _futureDokter = _service.getAllDokter();
    });
    await _futureDokter;
  }

  Future<void> _bukaForm({Dokter? dokter}) async {
    final hasilRefresh = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormDokterScreen(dokter: dokter)),
    );

    if (hasilRefresh == true && mounted) await _muatData();
  }

  void _bukaQrCode(Dokter dokter) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QrCodeScreen(dokter: dokter)),
    );
  }

  Future<void> _konfirmasiHapus(Dokter dokter) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: Colors.red),
        title: const Text('Hapus data dokter?'),
        content: Text('Data ${dokter.nama} akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || dokter.id == null) return;

    try {
      await _service.hapusDokter(dokter.id!, dokter.gambar);
      if (!mounted) return;
      await _muatData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${dokter.nama} berhasil dihapus.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus data: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

   return Scaffold(
  backgroundColor: colorScheme.surface,
  appBar: AppBar(
    title: const Text('Data Dokter'),
    centerTitle: false,
    actions: [
      // Tombol Scan QR
      IconButton(
        icon: const Icon(Icons.qr_code_scanner),
        tooltip: 'Scan QR',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ScanQrScreen(),
            ),
          );
        },
      ),

      // Tombol Refresh
      IconButton(
        tooltip: 'Muat ulang',
        onPressed: _muatData,
        icon: const Icon(Icons.refresh_rounded),
      ),
    ],
  ),
      body: FutureBuilder<List<Dokter>>(
        future: _futureDokter,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _StatusView(
              icon: Icons.cloud_off_rounded,
              title: 'Data tidak dapat dimuat',
              message: 'Periksa koneksi internet Anda lalu coba lagi.',
              actionLabel: 'Coba lagi',
              actionIcon: Icons.refresh_rounded,
              onAction: _muatData,
            );
          }

          final daftarDokter = snapshot.data ?? [];
          if (daftarDokter.isEmpty) {
            return RefreshIndicator(
              onRefresh: _muatData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * .65,
                    child: _StatusView(
                      icon: Icons.people_outline_rounded,
                      title: 'Belum ada data dokter',
                      message: 'Tambahkan dokter pertama untuk mulai mencatat data.',
                      actionLabel: 'Tambah dokter',
                      actionIcon: Icons.person_add_alt_1_rounded,
                      onAction: () => _bukaForm(),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _muatData,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: daftarDokter.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) return _ListHeader(total: daftarDokter.length);
                final dokter = daftarDokter[index - 1];
                return _DokterCard(
                  dokter: dokter,
                  onQrCode: () => _bukaQrCode(dokter),
                  onEdit: () => _bukaForm(dokter: dokter),
                  onDelete: () => _konfirmasiHapus(dokter),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Tambah'),
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            child: const Icon(Icons.groups_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daftar dokter', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text('$total dokter terdaftar', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DokterCard extends StatelessWidget {
  const _DokterCard({
    required this.dokter,
    required this.onQrCode,
    required this.onEdit,
    required this.onDelete,
  });

  final Dokter dokter;
  final VoidCallback onQrCode;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasImage = dokter.gambar?.isNotEmpty ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DokterAvatar(imageUrl: hasImage ? dokter.gambar : null),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dokter.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(icon: Icons.location_on_outlined, text: dokter.alamat),
                  const SizedBox(height: 5),
                  _InfoRow(icon: Icons.phone_outlined, text: dokter.noTelp),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      dokter.spesialisasi?.namaSpesialisasi ?? 'Spesialisasi belum tersedia',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<void>(
              tooltip: 'Aksi data',
              icon: const Icon(Icons.more_vert_rounded),
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: onQrCode,
                  child: const Row(
                    children: [
                      Icon(Icons.qr_code_rounded),
                      SizedBox(width: 12),
                      Text('QR Code'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  onTap: onEdit,
                  child: const Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 12),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  onTap: onDelete,
                  child: const Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 12),
                      Text('Hapus'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DokterAvatar extends StatelessWidget {
  const _DokterAvatar({this.imageUrl});
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 56,
      height: 56,
      child: ClipOval(
        child: imageUrl == null
            ? ColoredBox(
                color: colorScheme.primaryContainer,
                child: Icon(Icons.person_rounded, color: colorScheme.onPrimaryContainer),
              )
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                errorWidget: (_, __, ___) => ColoredBox(
                  color: colorScheme.primaryContainer,
                  child: Icon(Icons.person_rounded, color: colorScheme.onPrimaryContainer),
                ),
              ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Expanded(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              child: Icon(icon, size: 36),
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            OutlinedButton.icon(onPressed: onAction, icon: Icon(actionIcon), label: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
