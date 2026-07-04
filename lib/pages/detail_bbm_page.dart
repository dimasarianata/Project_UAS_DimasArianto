import 'package:flutter/material.dart';
import '../models/bbm_model.dart';
import 'form_pembelian_page.dart';

class DetailBbmPage extends StatelessWidget {
  final BbmModel bbm;

  const DetailBbmPage({super.key, required this.bbm});

  @override
  Widget build(BuildContext context) {
    Color bbmColor = const Color(0xFF005DAA); // Default Blue
    if (bbm.namaBbm.contains('Pertalite')) bbmColor = Colors.green[700]!;
    if (bbm.namaBbm.contains('Turbo')) bbmColor = Colors.red[900]!;
    if (bbm.namaBbm.contains('Lite')) bbmColor = Colors.orange[800]!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail ' + bbm.namaBbm),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.network(
              bbm.gambar.isNotEmpty ? bbm.gambar : 'https://images.unsplash.com/photo-1527018601619-a508a2be00cd?q=80&w=600',
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        bbm.namaBbm,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: bbmColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: bbmColor),
                        ),
                        child: Text(
                          'BBM Berkualitas',
                          style: TextStyle(color: bbmColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rp ' + bbm.harga.toString() + ' / Liter',
                    style: const TextStyle(fontSize: 20, color: Color(0xFFE21C26), fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 32),
                  const Text(
                    'Informasi Produk',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bahan Bakar Minyak berkualitas tinggi dari Pertamina yang dirancang untuk menjaga kebersihan mesin, menghasilkan pembakaran yang lebih sempurna, ramah lingkungan, dan efisiensi konsumsi bahan bakar yang maksimal.',
                    style: TextStyle(color: Colors.grey[700], height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.storage, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        'Ketersediaan Stok: ${bbm.stok} Liter',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE21C26),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FormPembelianPage(selectedBbm: bbm),
                          ),
                        );
                      },
                      child: const Text(
                        'Pesan Sekarang',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
