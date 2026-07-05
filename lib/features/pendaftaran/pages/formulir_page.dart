import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart' as dio_form;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_service.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';

class FormulirPage extends StatefulWidget {
  final Map<String, dynamic>? initialData; // Kita titipkan data lewat sini bray

  const FormulirPage({super.key, this.initialData});

  @override
  State<FormulirPage> createState() => _FormulirPageState();
}

class _FormulirPageState extends State<FormulirPage> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  bool _isSubmitting = false;

  List<String> _uploadedBerkasTypes = [];
  Map<String, String> _berkasStatuses = {};
  Map<String, String> _berkasNotes = {};

  // Step 1: Mahasantri
  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _nisnController = TextEditingController();
  final _tempatLahirController = TextEditingController();
  final _alamatController = TextEditingController();
  DateTime? _tanggalLahir;

  // Step 2: Orangtua
  final _namaAyahController = TextEditingController();
  final _pekerjaanAyahController = TextEditingController();
  final _waAyahController = TextEditingController();
  final _alamatAyahController = TextEditingController();

  final _namaIbuController = TextEditingController();
  final _pekerjaanIbuController = TextEditingController();
  final _waIbuController = TextEditingController();
  final _alamatIbuController = TextEditingController();

  final _namaWaliController = TextEditingController();
  final _pekerjaanWaliController = TextEditingController();
  final _waWaliController = TextEditingController();
  final _alamatWaliController = TextEditingController();

  // Berkas Dokumen
  PlatformFile? _fileKtp;
  PlatformFile? _fileKk;
  PlatformFile? _fileIjazah;
  PlatformFile? _fileSuratIzin;
  PlatformFile? _fileFoto;

  @override
  void initState() {
    super.initState();
    _loadDraftData();
  }

  Widget _buildRevisionView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: Colors.red.shade50,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.red.shade200)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.gpp_bad_rounded, color: Colors.red.shade700, size: 28),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mode Perbaikan Berkas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                        SizedBox(height: 4),
                        Text('Silakan unggah ulang hanya dokumen yang bermasalah di bawah ini sesuai instruksi panitia.', style: TextStyle(fontSize: 13, color: Colors.black54)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('BERKAS YANG HARUS DIPERBAIKI:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black54, letterSpacing: 1)),
          const SizedBox(height: 12),
          
          // FILTER TOMBOL: Hanya render berkas yang statusnya ditolak oleh panitia bray!
          if (_berkasStatuses['KTP'] == 'ditolak')
            _buildResponsiveUploadTile('Scan KTP Asli Santri / Wali (PDF)', 'KTP', _fileKtp, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileKtp = f); }, () => setState(() => _fileKtp = null)),
            
          if (_berkasStatuses['KK'] == 'ditolak')
            _buildResponsiveUploadTile('Scan Kartu Keluarga (KK) Asli (PDF)', 'KK', _fileKk, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileKk = f); }, () => setState(() => _fileKk = null)),
            
          if (_berkasStatuses['Ijazah'] == 'ditolak')
            _buildResponsiveUploadTile('Scan Ijazah Terakhir / SKL (PDF)', 'Ijazah', _fileIjazah, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileIjazah = f); }, () => setState(() => _fileIjazah = null)),
            
          if (_berkasStatuses['Surat Izin Orangtua'] == 'ditolak')
            _buildResponsiveUploadTile('Surat Izin Orangtua Bermaterai (PDF)', 'Surat Izin Orangtua', _fileSuratIzin, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileSuratIzin = f); }, () => setState(() => _fileSuratIzin = null)),
            
          if (_berkasStatuses['Pas Foto'] == 'ditolak')
            _buildResponsiveUploadTile('Pas Foto 3x4 (Format JPG/JPEG/PNG)', 'Pas Foto', _fileFoto, () async { final f = await _pickDocumentFile(isImageOnly: true); if (f != null) setState(() => _fileFoto = f); }, () => setState(() => _fileFoto = null)),
            
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitRevisionData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Kirim Perbaikan Berkas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  // FIX SINKRONISASI: Memuat data dari draft lokal SharedPreferences & list status berkas dari API
  // FIX MUTLAK PREFILL: Mengambil data langsung dari JSON Laravel jika draft lokal kosong
  // GANTI FUNGSI LOAD DRAFT JADI SUPER SIMPEL & PASTI ADA INI:
 Future<void> _loadDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Load draft lokal dulu seperti biasa
    setState(() {
      _nikController.text = prefs.getString('draft_nik') ?? '';
      _nisnController.text = prefs.getString('draft_nisn') ?? '';
      _tempatLahirController.text = prefs.getString('draft_tempat_lahir') ?? '';
      _alamatController.text = prefs.getString('draft_alamat') ?? '';
      String? tglStr = prefs.getString('draft_tanggal_lahir');
      if (tglStr != null) _tanggalLahir = DateTime.tryParse(tglStr);

      _namaAyahController.text = prefs.getString('draft_nama_ayah') ?? '';
      _pekerjaanAyahController.text = prefs.getString('draft_pekerjaan_ayah') ?? '';
      _waAyahController.text = prefs.getString('draft_wa_ayah') ?? '';
      _alamatAyahController.text = prefs.getString('draft_alamat_ayah') ?? '';

      _namaIbuController.text = prefs.getString('draft_nama_ibu') ?? '';
      _pekerjaanIbuController.text = prefs.getString('draft_pekerjaan_ibu') ?? '';
      _waIbuController.text = prefs.getString('draft_wa_ibu') ?? '';
      _alamatIbuController.text = prefs.getString('draft_alamat_ibu') ?? '';
    });

    try {
      final statusModel = await _apiService.getStatusPendaftaran();
      final m = statusModel.mahasantri;
      
      // AUTO PREFILL: Masukkan data server ke controller background bray
      if (m != null) {
        setState(() {
          if (_nikController.text.isEmpty) _nikController.text = m.nik ?? '';
          if (_nisnController.text.isEmpty) _nisnController.text = m.nisn ?? '';
          if (_tempatLahirController.text.isEmpty) _tempatLahirController.text = m.tempatLahir ?? '';
          if (_alamatController.text.isEmpty) _alamatController.text = m.alamat ?? '';
          if (_tanggalLahir == null && m.tanggalLahir != null) {
            _tanggalLahir = DateTime.tryParse(m.tanggalLahir!);
          }

          if (m.orangtua != null && m.orangtua!.isNotEmpty) {
            for (var ortu in m.orangtua!) {
              String tipe = ortu['tipe_hubungan'] ?? '';
              if (tipe == 'Ayah') {
                if (_namaAyahController.text.isEmpty) _namaAyahController.text = ortu['nama_lengkap'] ?? '';
                if (_pekerjaanAyahController.text.isEmpty) _pekerjaanAyahController.text = ortu['pekerjaan'] ?? '';
                if (_waAyahController.text.isEmpty) _waAyahController.text = ortu['no_wa'] ?? '';
                if (_alamatAyahController.text.isEmpty) _alamatAyahController.text = ortu['alamat'] ?? '';
              } else if (tipe == 'Ibu') {
                if (_namaIbuController.text.isEmpty) _namaIbuController.text = ortu['nama_lengkap'] ?? '';
                if (_pekerjaanIbuController.text.isEmpty) _pekerjaanIbuController.text = ortu['pekerjaan'] ?? '';
                if (_waIbuController.text.isEmpty) _waIbuController.text = ortu['no_wa'] ?? '';
                if (_alamatIbuController.text.isEmpty) _alamatIbuController.text = ortu['alamat'] ?? '';
              }
            }
          }
        });
      }

      if (statusModel.berkas.isNotEmpty) {
        setState(() {
          _uploadedBerkasTypes = statusModel.berkas
              .where((b) => b.fileAvailable && b.statusVerifikasi != 'ditolak')
              .map((b) => b.tipeBerkas ?? '')
              .toList();

          for (var b in statusModel.berkas) {
            if (b.tipeBerkas != null) {
              _berkasStatuses[b.tipeBerkas!] = b.statusVerifikasi ?? '';
              _berkasNotes[b.tipeBerkas!] = b.catatanRevisi ?? '';
            }
          }
        });
      }
    } catch (_) {}

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.namaUser != null) {
        _namaController.text = authProvider.namaUser!;
      }
    });
  }

  Future<void> _saveDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_nik', _nikController.text);
    await prefs.setString('draft_nisn', _nisnController.text);
    await prefs.setString('draft_tempat_lahir', _tempatLahirController.text);
    await prefs.setString('draft_alamat', _alamatController.text);
    if (_tanggalLahir != null) {
      await prefs.setString('draft_tanggal_lahir', _tanggalLahir!.toIso8601String());
    }
    await prefs.setString('draft_nama_ayah', _namaAyahController.text);
    await prefs.setString('draft_pekerjaan_ayah', _pekerjaanAyahController.text);
    await prefs.setString('draft_wa_ayah', _waAyahController.text);
    await prefs.setString('draft_alamat_ayah', _alamatAyahController.text);

    await prefs.setString('draft_nama_ibu', _namaIbuController.text);
    await prefs.setString('draft_pekerjaan_ibu', _pekerjaanIbuController.text);
    await prefs.setString('draft_wa_ibu', _waIbuController.text);
    await prefs.setString('draft_alamat_ibu', _alamatIbuController.text);

    await prefs.setString('draft_nama_wali', _namaWaliController.text);
    await prefs.setString('draft_pekerjaan_wali', _pekerjaanWaliController.text);
    await prefs.setString('draft_wa_wali', _waWaliController.text);
    await prefs.setString('draft_alamat_wali', _alamatWaliController.text);
  }

  Future<void> _clearDraftData() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = [
      'draft_nik', 'draft_nisn', 'draft_tempat_lahir', 'draft_alamat', 'draft_tanggal_lahir',
      'draft_nama_ayah', 'draft_pekerjaan_ayah', 'draft_wa_ayah', 'draft_alamat_ayah',
      'draft_nama_ibu', 'draft_pekerjaan_ibu', 'draft_wa_ibu', 'draft_alamat_ibu',
      'draft_nama_wali', 'draft_pekerjaan_wali', 'draft_wa_wali', 'draft_alamat_wali'
    ];
    for (var key in keys) {
      await prefs.remove(key);
    }
  }

  bool _isValidPhoneNumber(String value) {
    return value.startsWith('08') || value.startsWith('+62');
  }

  bool _validateCurrentStep() {
    if (_currentStep == 0) {
      if (_nikController.text.length != 16) {
        _showErrorAlert('Nomor NIK Santri harus berjumlah pas 16 digit!'); return false;
      }
      if (_nisnController.text.length != 10) {
        _showErrorAlert('Nomor NISN Santri harus berjumlah pas 10 digit!'); return false;
      }
      if (_tempatLahirController.text.isEmpty || _alamatController.text.isEmpty || _tanggalLahir == null) {
        _showErrorAlert('Mohon lengkapi seluruh bidang data pribadi santri!'); return false;
      }
    } else if (_currentStep == 1) {
      if (_namaAyahController.text.isEmpty || _pekerjaanAyahController.text.isEmpty || _alamatAyahController.text.isEmpty ||
          _namaIbuController.text.isEmpty || _pekerjaanIbuController.text.isEmpty || _alamatIbuController.text.isEmpty) {
        _showErrorAlert('Data Ayah Kandung & Ibu Kandung wajib diisi lengkap!'); return false;
      }
      if (_waAyahController.text.length < 10 || _waAyahController.text.length > 13 || !_isValidPhoneNumber(_waAyahController.text)) {
        _showErrorAlert('Nomor WA Ayah harus 10-13 digit dan diawali 08 atau +62!'); return false;
      }
      if (_waIbuController.text.length < 10 || _waIbuController.text.length > 13 || !_isValidPhoneNumber(_waIbuController.text)) {
        _showErrorAlert('Nomor WA Ibu harus 10-13 digit dan diawali 08 atau +62!'); return false;
      }
    } else if (_currentStep == 2) {
      if (_fileKtp == null && !_uploadedBerkasTypes.contains('KTP')) {
        _showErrorAlert('Berkas Scan KTP wajib dipilih!'); return false;
      }
      if (_fileKk == null && !_uploadedBerkasTypes.contains('KK')) {
        _showErrorAlert('Berkas Scan Kartu Keluarga (KK) wajib dipilih!'); return false;
      }
    }
    return true;
  }

  void _showErrorAlert(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red.shade800, content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold))));
  }

  @override
  void dispose() {
    _namaController.dispose(); _nikController.dispose(); _nisnController.dispose();
    _tempatLahirController.dispose(); _alamatController.dispose();
    _namaAyahController.dispose(); _pekerjaanAyahController.dispose(); _waAyahController.dispose(); _alamatAyahController.dispose();
    _namaIbuController.dispose(); _pekerjaanIbuController.dispose(); _waIbuController.dispose(); _alamatIbuController.dispose();
    _namaWaliController.dispose(); _pekerjaanWaliController.dispose(); _waWaliController.dispose(); _alamatWaliController.dispose();
    super.dispose();
  }

  Future<PlatformFile?> _pickDocumentFile({required bool isImageOnly}) async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: isImageOnly ? ['jpg', 'jpeg', 'png'] : ['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    if (file.size > 4 * 1024 * 1024) {
      _showErrorAlert('Ukuran berkas "${file.name}" terlalu besar! Batas maksimal adalah 4MB.');
      return null;
    }
    return file;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2010),
      firstDate: DateTime(1995),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _tanggalLahir = picked);
      _saveDraftData();
    }
  }

  Future<void> _submitWizardData({bool bypassValidation = false}) async {
    if (!bypassValidation && !_validateCurrentStep()) return;
    setState(() => _isSubmitting = true);

    try {
      final maxByteSize = 4 * 1024 * 1024;
      if ((_fileKtp?.size ?? 0) > maxByteSize || (_fileKk?.size ?? 0) > maxByteSize) {
        _showErrorAlert('Gagal mengirim! Ukuran berkas formulir pendaftaran ini melebihi batas maksimal 4MB.');
        setState(() => _isSubmitting = false);
        return;
      }

      String formattedDate = "${_tanggalLahir!.year}-${_tanggalLahir!.month.toString().padLeft(2, '0')}-${_tanggalLahir!.day.toString().padLeft(2, '0')}";

      Map<String, dynamic> bodyFields = {
        'nik': _nikController.text,
        'nisn': _nisnController.text,
        'jenis_kelamin': 'L',
        'tempat_lahir': _tempatLahirController.text,
        'alamat': _alamatController.text,
        'tanggal_lahir': formattedDate,
        
        'orangtua[0][tipe_hubungan]': 'Ayah',
        'orangtua[0][nama_lengkap]': _namaAyahController.text,
        'orangtua[0][pekerjaan]': _pekerjaanAyahController.text,
        'orangtua[0][alamat]': _alamatAyahController.text,
        'orangtua[0][no_wa]': _waAyahController.text,

        'orangtua[1][tipe_hubungan]': 'Ibu',
        'orangtua[1][nama_lengkap]': _namaIbuController.text,
        'orangtua[1][pekerjaan]': _pekerjaanIbuController.text,
        'orangtua[1][alamat]': _alamatIbuController.text,
        'orangtua[1][no_wa]': _waIbuController.text,
      };

      if (_namaWaliController.text.isNotEmpty) {
        bodyFields.addAll({
          'orangtua[2][tipe_hubungan]': 'Wali',
          'orangtua[2][nama_lengkap]': _namaWaliController.text,
          'orangtua[2][pekerjaan]': _pekerjaanWaliController.text,
          'orangtua[2][alamat]': _alamatWaliController.text,
          'orangtua[2][no_wa]': _waWaliController.text,
        });
      }

      dio_form.FormData formData = dio_form.FormData.fromMap(bodyFields);

      final filesMap = {
        'berkas[ktp]': _fileKtp,
        'berkas[kk]': _fileKk,
        'berkas[ijazah]': _fileIjazah,
        'berkas[surat_izin_orangtua]': _fileSuratIzin,
        'berkas[pas_foto]': _fileFoto,
      };

      for (var entry in filesMap.entries) {
        if (entry.value != null && entry.value!.bytes != null) {
          formData.files.add(MapEntry(
            entry.key,
            dio_form.MultipartFile.fromBytes(entry.value!.bytes!, filename: entry.value!.name),
          ));
        }
      }

      await _apiService.submitPendaftaran(formData);
      await _clearDraftData();
      if (mounted) {
        // MEMANUSIAKAN: Menghapus kata "database Ma'had" bray
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Data pendaftaran Anda berhasil disimpan dan dikirim ke panitia seleksi.')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        if (e is dio_form.DioException && e.response != null) {
          final serverMessage = e.response?.data['message'] ?? 'Data tidak valid.';
          // MEMANUSIAKAN: Menghapus kata "Ditolak Laravel" bray
          _showErrorAlert('Gagal mengirim berkas: $serverMessage');
        } else {
          // MEMANUSIAKAN: Menghapus kata "Kandaskan Pengiriman" bray
          _showErrorAlert('Terjadi gangguan koneksi internet. Silakan coba kirim ulang beberapa saat lagi.');
        }
      }
    }
  }

  Future<void> _submitRevisionData() async {
    if (_berkasStatuses['KTP'] == 'ditolak' && _fileKtp == null) {
      _showErrorAlert('Berkas Scan KTP wajib diunggah ulang!'); return;
    }
    if (_berkasStatuses['KK'] == 'ditolak' && _fileKk == null) {
      _showErrorAlert('Berkas Scan Kartu Keluarga (KK) wajib diunggah ulang!'); return;
    }
    if (_berkasStatuses['Ijazah'] == 'ditolak' && _fileIjazah == null) {
      _showErrorAlert('Berkas Scan Ijazah wajib diunggah ulang!'); return;
    }
    if (_berkasStatuses['Surat Izin Orangtua'] == 'ditolak' && _fileSuratIzin == null) {
      _showErrorAlert('Surat Izin Orangtua wajib diunggah ulang!'); return;
    }
    if (_berkasStatuses['Pas Foto'] == 'ditolak' && _fileFoto == null) {
      _showErrorAlert('Pas Foto wajib diunggah ulang!'); return;
    }

    // Kirim data langsung bypass form wizard
    _submitWizardData(bypassValidation: true);
  }

  @override
 @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 750;
    // Cek apakah masuk mode revisi berkas bray
    bool isRevisionMode = _berkasStatuses.values.contains('ditolak');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          isRevisionMode ? 'Perbaikan Berkas Pendaftaran' : 'Form Pendaftaran Beasiswa 100%', 
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 15)
        ),
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.black87), onPressed: () => Navigator.pop(context)),
      ),
      body: _isSubmitting 
        ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: Colors.green), SizedBox(height: 16), Text('Sedang mengunggah berkas dokumen...', style: TextStyle(fontWeight: FontWeight.w500))]))
        : isRevisionMode 
            ? _buildRevisionView() // JIKA REVISI: Tampilkan view ringkas tanpa stepper bray!
            : Form(
                key: _formKey,
                child: Stepper(
                  // ... sisa widget Stepper bawaan ke bawah biarkan utuh ...
              type: isMobile ? StepperType.vertical : StepperType.horizontal,
              currentStep: _currentStep,
              onStepContinue: () {
                if (_validateCurrentStep()) {
                  _saveDraftData();
                  if (_currentStep < 3) {
                    setState(() => _currentStep += 1);
                  } else {
                    _submitWizardData();
                  }
                }
              },
              onStepCancel: () {
                if (_currentStep > 0) setState(() => _currentStep -= 1);
              },
              controlsBuilder: (BuildContext context, ControlsDetails details) {
                return Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton(
                        onPressed: details.onStepContinue,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
                        child: Text(_currentStep == 3 ? 'Kirim Berkas Pendaftaran' : 'Lanjut', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      if (_currentStep > 0)
                        OutlinedButton(
                          onPressed: details.onStepCancel,
                          style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.green.shade700), padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14)),
                          child: Text('Kembali', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                );
              },
              steps: [
                Step(isActive: _currentStep >= 0, state: _currentStep > 0 ? StepState.complete : StepState.indexed, title: const Text('Santri'), content: _buildBiodataStep()),
                Step(isActive: _currentStep >= 1, state: _currentStep > 1 ? StepState.complete : StepState.indexed, title: const Text('Keluarga'), content: _buildOrangTuaStep()),
                Step(isActive: _currentStep >= 2, state: _currentStep > 2 ? StepState.complete : StepState.indexed, title: const Text('Berkas'), content: _buildBerkasStep()),
                Step(isActive: _currentStep >= 3, state: StepState.indexed, title: const Text('Review'), content: _buildReviewStep()),
              ],
            ),
          ),
    );
  }

  Widget _buildBiodataStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField('Nama Lengkap (Otomatis Sesuai Akun)', _namaController, Icons.person, readOnly: true),
        const SizedBox(height: 16),
        _buildTextField('NIK (Wajib 16 Digit Angka)', _nikController, Icons.credit_card, maxLength: 16, keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField('NISN (Wajib 10 Digit Angka)', _nisnController, Icons.badge_outlined, maxLength: 10, keyboardType: TextInputType.number),
        const SizedBox(height: 16),
        _buildTextField('Tempat Lahir', _tempatLahirController, Icons.location_city),
        const SizedBox(height: 16),
        const Text('Tanggal Lahir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectDate(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_tanggalLahir == null ? 'Klik untuk memilih tanggal lahir' : "${_tanggalLahir!.day.toString().padLeft(2,'0')}-${_tanggalLahir!.month.toString().padLeft(2,'0')}-${_tanggalLahir!.year}", style: const TextStyle(fontSize: 14)),
                const Icon(Icons.calendar_month, color: Colors.green),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildTextField('Alamat Domisili Lengkap', _alamatController, Icons.home, maxLines: 3),
      ],
    );
  }

  Widget _buildOrangTuaStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildParentSection('Data Ayah Kandung', _namaAyahController, _pekerjaanAyahController, _waAyahController, _alamatAyahController),
        const SizedBox(height: 24),
        // FIX IDENTIFIER: Mengganti _namaIguController ke _namaIbuController asli biar gak error linting
        _buildParentSection('Data Ibu Kandung', _namaIbuController, _pekerjaanIbuController, _waIbuController, _alamatIbuController),
        const SizedBox(height: 24),
        _buildParentSection('Data Wali (Kosongkan jika tidak ada)', _namaWaliController, _pekerjaanWaliController, _waWaliController, _alamatWaliController),
      ],
    );
  }

  Widget _buildParentSection(String title, TextEditingController name, TextEditingController job, TextEditingController wa, TextEditingController addr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green)),
        const Divider(),
        _buildTextField('Nama Lengkap', name, Icons.person_outline),
        const SizedBox(height: 14),
        _buildTextField('Pekerjaan Utama', job, Icons.work_outline),
        const SizedBox(height: 14),
        _buildTextField('No WhatsApp Aktif (Maks 13 Digit)', wa, Icons.phone_android, maxLength: 13, keyboardType: TextInputType.phone),
        const SizedBox(height: 14),
        _buildTextField('Alamat Rumah', addr, Icons.location_on_outlined),
      ],
    );
  }

  Widget _buildBerkasStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Unggah Berkas Persyaratan (Sesuai Kriteria Ekstensi, Maks 4MB)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        // Ubah parameter pemanggilannya menjadi seperti ini bray:
        _buildResponsiveUploadTile('Scan KTP Asli Santri (PDF)', 'KTP', _fileKtp, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileKtp = f); }, () => setState(() => _fileKtp = null)),
        _buildResponsiveUploadTile('Scan Kartu Keluarga (KK) Asli (PDF)', 'KK', _fileKk, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileKk = f); }, () => setState(() => _fileKk = null)),
        _buildResponsiveUploadTile('Scan Ijazah Terakhir / SKL (PDF)', 'Ijazah', _fileIjazah, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileIjazah = f); }, () => setState(() => _fileIjazah = null)),
        _buildResponsiveUploadTile('Surat Izin Orangtua Bermaterai (PDF)', 'Surat Izin Orangtua', _fileSuratIzin, () async { final f = await _pickDocumentFile(isImageOnly: false); if (f != null) setState(() => _fileSuratIzin = f); }, () => setState(() => _fileSuratIzin = null)),
        _buildResponsiveUploadTile('Pas Foto 3x4 (Format JPG/JPEG/PNG)', 'Pas Foto', _fileFoto, () async { final f = await _pickDocumentFile(isImageOnly: true); if (f != null) setState(() => _fileFoto = f); }, () => setState(() => _fileFoto = null)),
      ],
    );
  }

  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: Colors.amber.shade50,
          elevation: 0,
          child: const Padding(
            padding: EdgeInsets.all(14.0),
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, color: Colors.amber),
                SizedBox(width: 12),
                Expanded(child: Text('Review kembali berkas Anda. Data yang sudah dikirim tidak dapat diubah secara mandiri sebelum diverifikasi panitia.', style: TextStyle(fontSize: 13, color: Colors.black87))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _reviewRow('NIK Calon Santri', _nikController.text),
        _reviewRow('NISN Asal Sekolah', _nisnController.text),
        _reviewRow('Nama Lengkap Ayah', _namaAyahController.text),
        _reviewRow('Nama Lengkap Ibu', _namaIbuController.text),
        _reviewRow('Dokumen KTP', _fileKtp != null ? '${_fileKtp!.name} (✓)' : (_uploadedBerkasTypes.contains('KTP') ? 'Tersimpan Aman di Server (✓)' : 'KOSONG')),
        _reviewRow('Dokumen KK', _fileKk != null ? '${_fileKk!.name} (✓)' : (_uploadedBerkasTypes.contains('KK') ? 'Tersimpan Aman di Server (✓)' : 'KOSONG')),
      ],
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13))),
          Text(value.isEmpty ? '-' : value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildResponsiveUploadTile(String title, String typeKey, PlatformFile? file, VoidCallback onPick, VoidCallback onDelete) {
    bool isUploadedNow = file != null;
    String status = _berkasStatuses[typeKey] ?? '';
    bool isExistInServer = _uploadedBerkasTypes.contains(typeKey);
    bool isRejected = status == 'ditolak';
    
    bool showSuccess = isUploadedNow || (isExistInServer && !isRejected);
    
   String subtitleText = 'Belum ada file dipilih';
    if (isUploadedNow) {
      subtitleText = file.name;
    } else if (isExistInServer && !isRejected) {
      // MEMANUSIAKAN: Menghapus kata "server pesantren" bray
      subtitleText = '✓ Aman (Dokumen ini sudah tersimpan dan valid)';
    } else if (isRejected && !isUploadedNow) {
      // FIX UI: Tampilkan pesan merah error penolakan beserta catatan revisi dari panitia bray!
      subtitleText = '❌ REVISI PANITIA: ${_berkasNotes[typeKey] ?? "Berkas ditolak."}';
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isRejected && !isUploadedNow ? Colors.red.shade50 : Colors.grey.shade50, 
        borderRadius: BorderRadius.circular(8), 
        border: Border.all(color: isRejected && !isUploadedNow ? Colors.red.shade200 : Colors.grey.shade200)
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          bool smallCard = constraints.maxWidth < 450;
          Widget fileInfo = Row(
            children: [
              Icon(
                showSuccess ? Icons.check_circle : (isRejected ? Icons.cancel : Icons.cloud_upload_outlined), 
                color: showSuccess ? Colors.green : (isRejected ? Colors.red.shade700 : Colors.grey), 
                size: 22
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText, 
                      style: TextStyle(color: showSuccess ? Colors.green.shade700 : (isRejected ? Colors.red.shade900 : Colors.black45), fontSize: 11, fontWeight: isRejected ? FontWeight.w500 : FontWeight.normal), 
                      maxLines: 2, 
                      overflow: TextOverflow.ellipsis
                    ),
                  ],
                ),
              ),
            ],
          );

          Widget actionButton = SizedBox(
            height: 36,
            child: OutlinedButton(
              onPressed: isUploadedNow ? onDelete : onPick,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: isRejected && !isUploadedNow ? Colors.red.shade700 : Colors.green.shade700), 
                padding: const EdgeInsets.symmetric(horizontal: 16)
              ),
              child: Text(
                isUploadedNow ? 'Hapus' : (isExistInServer && !isRejected ? 'Ganti File' : 'Pilih File'), 
                style: TextStyle(color: isUploadedNow ? Colors.red : (isRejected ? Colors.red.shade700 : Colors.green), fontSize: 12, fontWeight: FontWeight.bold)
              ),
            ),
          );

          return smallCard 
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [fileInfo, const SizedBox(height: 12), actionButton])
              : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: fileInfo), const SizedBox(width: 12), actionButton]);
        },
      ),
    );
  }
  // POTONGAN KODE YANG HILANG (TARUH DI PALING BAWAH FILE SEBELUM TANDA } ):
  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int? maxLength, int maxLines = 1, TextInputType? keyboardType, bool readOnly = false}) {
    return TextFormField(
      controller: controller,
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onChanged: (_) => _saveDraftData(),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      ),
    );
  }
}