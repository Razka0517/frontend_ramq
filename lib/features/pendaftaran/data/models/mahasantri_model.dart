class MahasantriStatusModel {
  final MahasantriData? mahasantri;
  final List<BerkasItemData> berkas; // <-- TAMBAHKAN LIST BERKAS INI
  final JadwalData? jadwal;
  final HasilData? hasil;

  MahasantriStatusModel({this.mahasantri, this.berkas = const [], this.jadwal, this.hasil});

  factory MahasantriStatusModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    if (data == null) return MahasantriStatusModel();
    
    // Parsing data array berkas dari laravel
    var listBerkas = data['berkas'] as List?;
    List<BerkasItemData> berkasData = listBerkas != null 
        ? listBerkas.map((i) => BerkasItemData.fromJson(i)).toList() 
        : [];

    return MahasantriStatusModel(
      mahasantri: data['mahasantri'] != null ? MahasantriData.fromJson(data['mahasantri']) : null,
      berkas: berkasData, // <-- MASUKKAN KE CONSTRUCTOR
      jadwal: data['jadwal'] != null ? JadwalData.fromJson(data['jadwal']) : null,
      hasil: data['hasil'] != null ? HasilData.fromJson(data['hasil']) : null,
    );
  }
}

class MahasantriData {
  final String? idMahasantri;
  final String? namaLengkap;
  final String? status;
  final bool profileCompleted;
  final bool orangtuaCompleted;
  final bool documentsCompleted;

  MahasantriData({
    this.idMahasantri,
    this.namaLengkap,
    this.status,
    this.profileCompleted = false,
    this.orangtuaCompleted = false,
    this.documentsCompleted = false,
  });

  factory MahasantriData.fromJson(Map<String, dynamic> json) {
    return MahasantriData(
      idMahasantri: json['id_mahasantri']?.toString(),
      namaLengkap: json['nama_lengkap'],
      status: json['status'],
      profileCompleted: json['profile_completed'] ?? false,
      orangtuaCompleted: json['orangtua_completed'] ?? false,
      documentsCompleted: json['documents_completed'] ?? false,
    );
  }
}

class JadwalData {
  final String? idJadwal;
  final String? tanggal;
  final String? jam;
  final String? linkZoom;
  final String? statusJadwal;

  JadwalData({this.idJadwal, this.tanggal, this.jam, this.linkZoom, this.statusJadwal});

  factory JadwalData.fromJson(Map<String, dynamic> json) {
    return JadwalData(
      idJadwal: json['id_jadwal'],
      tanggal: json['tanggal'],
      jam: json['jam'],
      linkZoom: json['link_zoom'],
      statusJadwal: json['status_jadwal'],
    );
  }
}

class HasilData {
  final String? idHasil;
  final int? totalNilai;
  final String? status;

  HasilData({this.idHasil, this.totalNilai, this.status});

  factory HasilData.fromJson(Map<String, dynamic> json) {
    return HasilData(
      idHasil: json['id_hasil'],
      totalNilai: json['total_nilai'],
      status: json['status'],
    );
  }
}

class BerkasItemData {
  final String? tipeBerkas;
  final bool fileAvailable;

  BerkasItemData({this.tipeBerkas, this.fileAvailable = false});

  factory BerkasItemData.fromJson(Map<String, dynamic> json) {
    return BerkasItemData(
      tipeBerkas: json['tipe_berkas'] ?? json['tipe'],
      fileAvailable: json['file_available'] ?? (json['file_path'] != null),
    );
  }
}