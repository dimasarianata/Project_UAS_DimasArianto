class TransaksiModel {
  final int id;
  final String namaPembeli;
  final String jenisBbm;
  final int jumlahLiter;
  final int totalHarga;
  final String tanggal;

  TransaksiModel({
    required this.id,
    required this.namaPembeli,
    required this.jenisBbm,
    required this.jumlahLiter,
    required this.totalHarga,
    required this.tanggal,
  });

  factory TransaksiModel.fromJson(Map<String, dynamic> json) {
    return TransaksiModel(
      id: int.parse(json['id'].toString()),
      namaPembeli: json['nama_pembeli'],
      jenisBbm: json['jenis_bbm'],
      jumlahLiter: int.parse(json['jumlah_liter'].toString()),
      totalHarga: int.parse(json['total_harga'].toString()),
      tanggal: json['tanggal'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama_pembeli': namaPembeli,
    'jenis_bbm': jenisBbm,
    'jumlah_liter': jumlahLiter,
    'total_harga': totalHarga,
    'tanggal': tanggal,
  };
}
