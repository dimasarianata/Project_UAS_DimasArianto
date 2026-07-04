import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/bbm_model.dart';
import '../models/transaksi_model.dart';
import '../services/api_service.dart';

class FormPembelianPage extends StatefulWidget {
  final BbmModel? selectedBbm;
  final TransaksiModel? editTransaksi;

  const FormPembelianPage({super.key, this.selectedBbm, this.editTransaksi});

  @override
  State<FormPembelianPage> createState() => _FormPembelianPageState();
}

class _FormPembelianPageState extends State<FormPembelianPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _literController = TextEditingController();
  final _totalController = TextEditingController();
  final _tanggalController = TextEditingController();
  
  List<BbmModel> _bbmList = [];
  BbmModel? _currentBbm;
  bool _isLoading = false;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.editTransaksi != null;
    _loadBbmData();
    _initFormFields();
  }

  void _initFormFields() async {
    if (_isEdit) {
      final t = widget.editTransaksi!;
      _namaController.text = t.namaPembeli;
      _literController.text = t.jumlahLiter.toString();
      _totalController.text = t.totalHarga.toString();
      _tanggalController.text = t.tanggal;
    } else {
      final prefs = await SharedPreferences.getInstance();
      _namaController.text = prefs.getString('user_nama') ?? '';
      _tanggalController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
  }

  void _loadBbmData() async {
    try {
      final list = await ApiService.getBbm();
      setState(() {
        _bbmList = list;
        if (_isEdit) {
          _currentBbm = _bbmList.firstWhere(
            (b) => b.namaBbm == widget.editTransaksi!.jenisBbm,
            orElse: () => _bbmList.isNotEmpty ? _bbmList.first : BbmModel(id:0, namaBbm:'', harga:0, stok:0, gambar:''),
          );
        } else if (widget.selectedBbm != null) {
          _currentBbm = _bbmList.firstWhere(
            (b) => b.id == widget.selectedBbm!.id,
            orElse: () => _bbmList.first,
          );
        } else if (_bbmList.isNotEmpty) {
          _currentBbm = _bbmList.first;
        }
        _calculateTotal();
      });
    } catch (e) {
      print('Gagal load BBM: ' + e.toString());
    }
  }

  void _calculateTotal() {
    if (_currentBbm != null && _literController.text.isNotEmpty) {
      final liters = int.tryParse(_literController.text) ?? 0;
      final total = liters * _currentBbm!.harga;
      _totalController.text = total.toString();
    } else {
      _totalController.text = '0';
    }
  }

  void _simpanTransaksi() async {
    if (_formKey.currentState!.validate() && _currentBbm != null) {
      setState(() { _isLoading = true; });

      bool success = false;
      if (_isEdit) {
        success = await ApiService.updateTransaksi(
          id: widget.editTransaksi!.id,
          namaPembeli: _namaController.text.trim(),
          jenisBbm: _currentBbm!.namaBbm,
          jumlahLiter: int.parse(_literController.text),
          totalHarga: int.parse(_totalController.text),
          tanggal: _tanggalController.text,
        );
      } else {
        success = await ApiService.insertTransaksi(
          namaPembeli: _namaController.text.trim(),
          jenisBbm: _currentBbm!.namaBbm,
          jumlahLiter: int.parse(_literController.text),
          totalHarga: int.parse(_totalController.text),
          tanggal: _tanggalController.text,
        );
      }

      setState(() { _isLoading = false; });

      if (success) {
        // Kurangi saldo user dummy di lokal jika pesan baru
        if (!_isEdit) {
          final prefs = await SharedPreferences.getInstance();
          double saldo = prefs.getDouble('user_saldo') ?? 500000.0;
          double total = double.parse(_totalController.text);
          prefs.setDouble('user_saldo', saldo - total);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit ? 'Transaksi berhasil diperbarui!' : 'Transaksi berhasil disimpan!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Gagal Menyimpan'),
            content: const Text('Pastikan koneksi internet aktif dan backend REST API berjalan dengan baik.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Pembelian' : 'Form Pembelian BBM'),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _isEdit ? 'Form Update Pembelian' : 'Pemesanan BBM Pertamina',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF005DAA)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      
                      // Field Nama Pembeli
                      TextFormField(
                        controller: _namaController,
                        decoration: InputDecoration(
                          labelText: 'Nama Pembeli',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Nama pembeli harus diisi';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Jenis BBM
                      DropdownButtonFormField<BbmModel>(
                        value: _currentBbm,
                        decoration: InputDecoration(
                          labelText: 'Jenis BBM',
                          prefixIcon: const Icon(Icons.local_gas_station),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _bbmList.map((BbmModel bbm) {
                          return DropdownMenuItem<BbmModel>(
                            value: bbm,
                            child: Text(bbm.namaBbm + ' (Rp ' + bbm.harga.toString() + '/L)'),
                          );
                        }).toList(),
                        onChanged: (BbmModel? newValue) {
                          setState(() {
                            _currentBbm = newValue;
                            _calculateTotal();
                          });
                        },
                        validator: (value) => value == null ? 'Pilih jenis BBM' : null,
                      ),
                      const SizedBox(height: 16),

                      // Jumlah Liter
                      TextFormField(
                        controller: _literController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Jumlah Liter',
                          prefixIcon: const Icon(Icons.colorize_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (val) => _calculateTotal(),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Masukkan jumlah liter';
                          final numVal = int.tryParse(value);
                          if (numVal == null || numVal <= 0) return 'Masukkan angka liter yang valid';
                          if (_currentBbm != null && numVal > _currentBbm!.stok) {
                            return 'Jumlah liter melebihi ketersediaan stok (' + _currentBbm!.stok.toString() + ' L)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Harga per Liter (Read-Only)
                      TextFormField(
                        enabled: false,
                        decoration: InputDecoration(
                          labelText: 'Harga per Liter (Rp)',
                          prefixIcon: const Icon(Icons.monetization_on_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        controller: TextEditingController(
                          text: _currentBbm != null ? _currentBbm!.harga.toString() : '0'
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Total Harga (Read-Only & Otomatis)
                      TextFormField(
                        controller: _totalController,
                        enabled: false,
                        decoration: InputDecoration(
                          labelText: 'Total Harga (Otomatis)',
                          prefixIcon: const Icon(Icons.payments_outlined),
                          filled: true,
                          fillColor: Colors.blue[50],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16),
                      ),
                      const SizedBox(height: 16),

                      // Tanggal Transaksi
                      TextFormField(
                        controller: _tanggalController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Tanggal Transaksi',
                          prefixIcon: const Icon(Icons.date_range),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2101),
                          );
                          if (pickedDate != null) {
                            String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
                            setState(() {
                              _tanggalController.text = formattedDate;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 28),

                      // Button Simpan
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE21C26),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _simpanTransaksi,
                        child: Text(
                          _isEdit ? 'Perbarui Transaksi' : 'Simpan Transaksi',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
