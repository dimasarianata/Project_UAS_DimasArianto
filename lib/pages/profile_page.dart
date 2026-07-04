import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _nama = 'User';
  String _email = 'email@domain.com';
  double _saldo = 0.0;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nama = prefs.getString('user_nama') ?? 'Pertamina User';
      _email = prefs.getString('user_email') ?? 'user@pertamina.com';
      _saldo = prefs.getDouble('user_saldo') ?? 500000.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: const Color(0xFF005DAA).withOpacity(0.1),
                    child: const Icon(Icons.person, size: 80, color: Color(0xFF005DAA)),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE21C26),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.qr_code_2, color: Colors.white, size: 24),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _nama,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              _email,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 24),
            
            // Card Detail Saldo
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Saldo Pembelian (LinkAja)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          'Rp ' + _saldo.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005DAA)),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF005DAA), foregroundColor: Colors.white),
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        setState(() {
                          _saldo += 100000;
                          prefs.setDouble('user_saldo', _saldo);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Top Up Berhasil!'), backgroundColor: Colors.green)
                        );
                      },
                      child: const Text('Top Up'),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // List Menu Profil
            _buildProfileMenuItem(Icons.wallet, 'Metode Pembayaran', 'LinkAja, Kartu Kredit, Debit'),
            _buildProfileMenuItem(Icons.security, 'Keamanan Akun', 'Ubah Password, PIN Transaksi'),
            _buildProfileMenuItem(Icons.contact_support_outlined, 'Pusat Bantuan', 'Hubungi Call Center 135'),
            _buildProfileMenuItem(Icons.info_outline, 'Syarat & Ketentuan', 'Ketentuan hukum MyPertamina'),
            
            const SizedBox(height: 40),
            
            // Button Keluar
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  await AuthService().logout();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                      (route) => false,
                    );
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar Akun', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileMenuItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF005DAA)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () {},
    );
  }
}
