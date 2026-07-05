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
  // TAMBAHAN FIELD UNTUK AUTO-PREFILL DI BACKGROUND BRAY
  final String? nik;
  final String? nisn;
  final String? tempatLahir;
  final String? alamat;
  final String? tanggalLahir;
  final List<dynamic>? orangtua;

  MahasantriData({
    this.idMahasantri,
    this.namaLengkap,
    this.status,
    this.profileCompleted = false,
    this.orangtuaCompleted = false,
    this.documentsCompleted = false,
    this.nik,
    this.nisn,
    this.tempatLahir,
    this.alamat,
    this.tanggalLahir,
    this.orangtua,
  });

  factory MahasantriData.fromJson(Map<String, dynamic> json) {
    return MahasantriData(
      idMahasantri: json['id_mahasantri']?.toString(),
      namaLengkap: json['nama_lengkap'],
      status: json['status'],
      profileCompleted: json['profile_completed'] ?? false,
      orangtuaCompleted: json['orangtua_completed'] ?? false,
      documentsCompleted: json['documents_completed'] ?? false,
      nik: json['nik']?.toString(),
      nisn: json['nisn']?.toString(),
      tempatLahir: json['tempat_lahir'],
      alamat: json['alamat'],
      tanggalLahir: json['tanggal_lahir'],
      orangtua: json['orangtua'] as List?, // Menampung array data orang tua dari Laravel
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
  final String? fileUrl; // <-- TAMBAHKAN FIELD INI BRAY

  HasilData({this.idHasil, this.totalNilai, this.status, this.fileUrl});

  factory HasilData.fromJson(Map<String, dynamic> json) {
    return HasilData(
      idHasil: json['id_hasil'],
      totalNilai: json['total_nilai'],
      status: json['status'],
      // Menerima field tautan PDF kelulusan (misal nama kolomnya file_url atau file_path) bray
      fileUrl: json['file_url'] ?? json['file_path'], 
    );
  }
}

class BerkasItemData {
  final String? tipeBerkas;
  final bool fileAvailable;
  final String? statusVerifikasi; // <-- TAMBAHKAN INI BRAY
  final String? catatanRevisi;    // <-- TAMBAHKAN INI BRAY

  BerkasItemData({
    this.tipeBerkas, 
    this.fileAvailable = false,
    this.statusVerifikasi, // <-- MASUKKAN KE CONSTRUCTOR
    this.catatanRevisi,    // <-- MASUKKAN KE CONSTRUCTOR
  });

  factory BerkasItemData.fromJson(Map<String, dynamic> json) {
    return BerkasItemData(
      tipeBerkas: json['tipe_berkas'] ?? json['tipe'],
      fileAvailable: json['file_available'] ?? (json['file_path'] != null),
      statusVerifikasi: json['status_verifikasi'], // <-- PARSING DARI JSON BACKEND
      catatanRevisi: json['catatan_revisi'],       // <-- PARSING DARI JSON BACKEND
    );
  }
}