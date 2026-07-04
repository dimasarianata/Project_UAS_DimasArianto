import 'package:flutter/material.dart';
import '../models/transaksi_model.dart';
import '../services/api_service.dart';
import 'form_pembelian_page.dart';

class RiwayatPembelianPage extends StatefulWidget {
  const RiwayatPembelianPage({super.key});

  @override
  State<RiwayatPembelianPage> createState() => _RiwayatPembelianPageState();
}

class _RiwayatPembelianPageState extends State<RiwayatPembelianPage> {
  late Future<List<TransaksiModel>> _futureTransaksi;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      _futureTransaksi = ApiService.getTransaksi();
    });
  }

  void _deleteTransaksi(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text('Apakah Anda yakin ingin menghapus data riwayat transaksi ini dari server MySQL?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              bool success = await ApiService.deleteTransaksi(id);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Transaksi Berhasil Dihapus!'), backgroundColor: Colors.red),
                );
                _refreshData();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gagal menghapus transaksi.'), backgroundColor: Colors.orange),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE21C26),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FormPembelianPage()),
          ).then((value) {
            if (value == true) _refreshData();
          });
        },
        child: const Icon(Icons.add_shopping_cart),
      ),
      body: RefreshIndicator(
        onRefresh: () async { _refreshData(); },
        child: FutureBuilder<List<TransaksiModel>>(
          future: _futureTransaksi,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.orange, size: 50),
                      const SizedBox(height: 12),
                      const Text(
                        'Gagal menghubungkan ke MySQL Database',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: _refreshData, child: const Text('Refresh')),
                    ],
                  ),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history_toggle_off, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    const Text('Belum ada transaksi pembelian BBM.'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE21C26), foregroundColor: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const FormPembelianPage()),
                        ).then((value) {
                          if (value == true) _refreshData();
                        });
                      },
                      child: const Text('Buat Pembelian Pertama'),
                    ),
                  ],
                ),
              );
            }

            final transaksiList = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: transaksiList.length,
              itemBuilder: (context, index) {
                final t = transaksiList[index];
                
                // Color Tag
                Color tagColor = const Color(0xFF005DAA);
                if (t.jenisBbm.contains('Pertalite')) tagColor = Colors.green[700]!;
                if (t.jenisBbm.contains('Turbo')) tagColor = Colors.red[900]!;
                if (t.jenisBbm.contains('Lite')) tagColor = Colors.orange[800]!;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: tagColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                t.jenisBbm,
                                style: TextStyle(color: tagColor, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                            Text(
                              t.tanggal,
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.namaPembeli,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  t.jumlahLiter.toString() + ' Liter x Rp ' + (t.totalHarga ~/ t.jumlahLiter).toString() + '/L',
                                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                            Text(
                              'Rp ' + t.totalHarga.toString(),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: const Color(0xFF005DAA)),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FormPembelianPage(editTransaksi: t),
                                  ),
                                ).then((value) {
                                  if (value == true) _refreshData();
                                });
                              },
                              icon: const Icon(Icons.edit, size: 16),
                              label: const Text('Edit'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: Colors.red),
                              onPressed: () => _deleteTransaksi(t.id),
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
