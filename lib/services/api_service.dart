import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bbm_model.dart';
import '../models/transaksi_model.dart';

class ApiService {
  // Ganti baseUrl sesuai dengan IP Address Server PHP Anda (Gunakan IP komputer/localhost)
  // Contoh: 'http://192.168.43.150/api_pertamina'
  static const String baseUrl = 'http://localhost/Backend%20Repository/Root';
  // 1. Ambil list produk BBM (GET)
  static Future<List<BbmModel>> getBbm() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_bbm.php'));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => BbmModel.fromJson(data)).toList();
      } else {
        throw Exception('Gagal mengambil data BBM: Status ' + response.statusCode.toString());
      }
    } catch (e) {
      throw Exception('Error Koneksi REST API: ' + e.toString());
    }
  }

  // 2. Ambil riwayat transaksi (GET)
  static Future<List<TransaksiModel>> getTransaksi() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_transaksi.php'));
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => TransaksiModel.fromJson(data)).toList();
      } else {
        throw Exception('Gagal mengambil riwayat transaksi');
      }
    } catch (e) {
      throw Exception('Error Koneksi REST API: ' + e.toString());
    }
  }

  // 3. Tambah transaksi pembelian (POST)
  static Future<bool> insertTransaksi({
    required String namaPembeli,
    required String jenisBbm,
    required int jumlahLiter,
    required int totalHarga,
    required String tanggal,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/insert_transaksi.php'),
        body: {
          'nama_pembeli': namaPembeli,
          'jenis_bbm': jenisBbm,
          'jumlah_liter': jumlahLiter.toString(),
          'total_harga': totalHarga.toString(),
          'tanggal': tanggal,
        },
      );
      if (response.statusCode == 200) {
        final res = json.decode(response.body);
        return res['status'] == 'success';
      }
      return false;
    } catch (e) {
      print('Error insert: ' + e.toString());
      return false;
    }
  }

  // 4. Update data transaksi pembelian (POST)
  static Future<bool> updateTransaksi({
    required int id,
    required String namaPembeli,
    required String jenisBbm,
    required int jumlahLiter,
    required int totalHarga,
    required String tanggal,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_transaksi.php'),
        body: {
          'id': id.toString(),
          'nama_pembeli': namaPembeli,
          'jenis_bbm': jenisBbm,
          'jumlah_liter': jumlahLiter.toString(),
          'total_harga': totalHarga.toString(),
          'tanggal': tanggal,
        },
      );
      if (response.statusCode == 200) {
        final res = json.decode(response.body);
        return res['status'] == 'success';
      }
      return false;
    } catch (e) {
      print('Error update: ' + e.toString());
      return false;
    }
  }

  // 5. Hapus data transaksi pembelian (POST)
  static Future<bool> deleteTransaksi(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_transaksi.php'),
        body: {
          'id': id.toString(),
        },
      );
      if (response.statusCode == 200) {
        final res = json.decode(response.body);
        return res['status'] == 'success';
      }
      return false;
    } catch (e) {
      print('Error delete: ' + e.toString());
      return false;
    }
  }
}
