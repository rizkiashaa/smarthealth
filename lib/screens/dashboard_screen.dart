import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'list_dokter_screens.dart';
import 'map_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen(title: 'Smart Health Login')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = <Map<String, String>>[
      {'label': 'Data Dokter', 'asset': 'assets/menu_doctor.png'},
      {'label': 'Jadwal', 'asset': 'assets/menu_schedule.png'},
      {'label': 'Peta', 'asset': 'assets/menu_map.png'},
      {'label': 'Riwayat', 'asset': 'assets/menu_history.png'},
      {'label': 'Profil', 'asset': 'assets/menu_profile.png'},
      {'label': 'Pengaturan', 'asset': 'assets/menu_settings.png'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: const Color(0xFF1F8A70),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: items.map((item) {
            return _MenuCard(
              label: item['label']!,
              assetPath: item['asset']!,
              onTap: () {
                if (item['label'] == 'Data Dokter') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ListDokterScreen(),
                    ),
                  );
                  return;
                }

                if (item['label'] == 'Peta') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MapScreen(
                        locations: [
                          {
                            'name': 'Puskesmas Pariwisata Sungailiat',
                            'lat': -1.8706607969913305,
                            'lng': 106.1153723374364,
                          },
                          {
                            'name': 'RSUD Depati Bahrin Sungailiat',
                            'lat': -1.8811265289335939,
                            'lng': 106.11459986129145,
                          },
                          {
                            'name': 'Puskesmas Pemali',
                            'lat': -1.8970356260558188,
                            'lng': 106.05699732948473,
                          },
                        ],
                      ),
                    ),
                  );
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${item['label']} belum diimplementasikan')),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String label;
  final String assetPath;
  final VoidCallback onTap;

  const _MenuCard({required this.label, required this.assetPath, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => const Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
