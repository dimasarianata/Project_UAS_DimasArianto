class BbmModel {
  final int id;
  final String namaBbm;
  final int harga;
  final int stok;
  final String gambar;

  BbmModel({
    required this.id,
    required this.namaBbm,
    required this.harga,
    required this.stok,
    required this.gambar,
  });

  factory BbmModel.fromJson(Map<String, dynamic> json) {
    return BbmModel(
      id: int.parse(json['id'].toString()),
      namaBbm: json['nama_bbm'],
      harga: int.parse(json['harga'].toString()),
      stok: int.parse(json['stok'].toString()),
      gambar: json['gambar'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama_bbm': namaBbm,
    'harga': harga,
    'stok': stok,
    'gambar': gambar,
  };
}
