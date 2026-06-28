import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../data/models/mahasantri_model.dart';
import '../../../core/network/api_service.dart';
import '../../landing/presentation/pages/landing_page.dart';
import 'formulir_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ApiService _apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        title: const Text('Portal PMB Ma\'had Rafifah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        // FIX BAR: Menghapus tombol refresh di sini sesuai request bray
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LandingPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<MahasantriStatusModel>(
        future: _apiService.getStatusPendaftaran(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Gagal menyambung ke server.\nPastikan koneksi internet aktif & backend menyala.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => setState(() {}),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                  ),
                ],
              ),
            );
          }

          final statusModel = snapshot.data;
          final mhs = statusModel?.mahasantri;
          final jadwal = statusModel?.jadwal;
          final hasil = statusModel?.hasil;

          // Antisipasi jika data mahasantri masih kosong/baru registrasi awal
          String namaUser = mhs?.namaLengkap ?? 'Mahasantri';

          return SingleChildScrollView(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24.0),
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeCard(namaUser),
                    const SizedBox(height: 24),
                    
                    isMobile 
                      ? Column(
                          children: [
                            _buildStatusCard(mhs),
                            const SizedBox(height: 24),
                            _buildDynamicActionCard(context, mhs, jadwal, hasil),
                            const SizedBox(height: 24),
                            _buildTimelineCard(mhs),
                            const SizedBox(height: 24),
                            _buildHelpCard(),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                children: [
                                  _buildStatusCard(mhs),
                                  const SizedBox(height: 24),
                                  _buildDynamicActionCard(context, mhs, jadwal, hasil),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 4,
                              child: Column(
                                children: [
                                  _buildTimelineCard(mhs),
                                  const SizedBox(height: 24),
                                  _buildHelpCard(),
                                ],
                              ),
                            ),
                          ],
                        ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeCard(String nama) {
    return Card(
      elevation: 0,
      color: Colors.green.shade700,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ahlan Wa Sahlan, $nama!', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Pantau berkas pendaftaran, verifikasi, jadwal tes seleksi, hingga pengumuman kelulusan almamater Andalusia MQ dalam satu dasbor.', style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 20),
            const Icon(Icons.mosque_rounded, size: 70, color: Colors.white24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(dynamic mhs) {
    double progress = 0.25;
    Color statusColor = Colors.orange;
    String keterangan = "Lengkapi biodata dan berkas pendaftaran wajib agar panitia bisa melakukan proses verifikasi dokumen.";
    String currentStatus = "Pendaftar Baru";

    if (mhs != null) {
      currentStatus = mhs.status ?? "Pendaftar Baru";
      bool isAllFormDone = (mhs.profileCompleted ?? false) && (mhs.orangtuaCompleted ?? false) && (mhs.documentsCompleted ?? false);
      
      if (isAllFormDone) {
        progress = 0.50;
        keterangan = "Berkas pendaftaran Anda telah lengkap tersimpan di sistem. Menunggu panitia melakukan pengecekan berkas.";
      }
      if (currentStatus == "Terverifikasi") {
        progress = 0.75;
        statusColor = Colors.blue;
        keterangan = "Berkas Anda telah lolos verifikasi. Silakan lihat room link seleksi ujian wawancara Anda di bawah.";
      } else if (currentStatus == "Lulus") {
        progress = 1.0;
        statusColor = Colors.green;
        keterangan = "Selamat! Anda dinyatakan LULUS sebagai mahasantri baru Ma'had Rafifah Andalusia MQ.";
      } else if (currentStatus == "Tidak Lulus") {
        progress = 1.0;
        statusColor = Colors.red;
        keterangan = "Mohon maaf, Anda dinyatakan belum lolos seleksi ujian pada gelombang penerimaan kali ini.";
      }
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PROGRESS PENDAFTARAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 1)),
            const SizedBox(height: 16),
            Row(
              children: [
                CircularProgressIndicator(value: progress, backgroundColor: Colors.grey.shade200, color: statusColor, strokeWidth: 8),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(currentStatus, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: statusColor)),
                      const SizedBox(height: 4),
                      Text(keterangan, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                    ],
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicActionCard(BuildContext context, dynamic mhs, dynamic jadwal, dynamic hasil) {
    bool isAllFormDone = mhs != null && (mhs.profileCompleted ?? false) && (mhs.orangtuaCompleted ?? false) && (mhs.documentsCompleted ?? false);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('INFORMASI & TINDAKAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 1)),
            const SizedBox(height: 16),
            
            if (!isAllFormDone) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(backgroundColor: Colors.green.shade50, child: const Icon(Icons.assignment_turned_in, color: Colors.green)),
                title: const Text('Isi Formulir & Berkas Wajib', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Lengkapi berkas biodata pendaftaran santri baru.'),
                trailing: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FormulirPage())).then((_) => setState(() {})),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                  child: const Text('Buka'),
                ),
              ),
            ] else if (mhs.status == "Pendaftar Baru" && isAllFormDone) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.hourglass_empty, color: Colors.amber),
                        SizedBox(width: 12),
                        Expanded(child: Text('Formulir terkirim! Data Anda sedang dalam antrean review oleh tim validator administrasi.', style: TextStyle(fontSize: 13, color: Colors.black87))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FormulirPage())).then((_) => setState(() {})),
                        icon: const Icon(Icons.edit_note, color: Colors.green),
                        label: const Text('Perbarui / Ganti Berkas', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.green.shade600)),
                      ),
                    )
                  ],
                ),
              ),
            ] else if (mhs.status == "Terverifikasi") ...[
              // FIX LOGIC ZOOM: Muncul teks menunggu jika panitia belum upload link zoom
              if (jadwal == null || jadwal.linkZoom == null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      Icon(Icons.hourglass_top_rounded, color: Colors.blue.shade800),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Berkas Anda telah Terverifikasi! Mohon menunggu panitia mengunggah jadwal resmi dan link ruang Zoom Ujian Seleksi Wawancara Anda.',
                          style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.video_call, color: Colors.blue.shade800),
                          const SizedBox(width: 8),
                          Text('Jadwal Ujian Seleksi Wawancara', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade900, fontSize: 15)),
                        ],
                      ),
                      const Divider(),
                      Text('Tanggal: ${jadwal.tanggal ?? "-"}', style: const TextStyle(fontWeight: FontWeight.w500)),
                      Text('Waktu  : ${jadwal.jam ?? "-"} WIB', style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Membuka Link Zoom: ${jadwal.linkZoom}')));
                          },
                          icon: const Icon(Icons.launch, size: 18, color: Colors.white),
                          label: const Text('Masuk Room Zoom Ujian', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ] else if (mhs.status == "Lulus" && hasil != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat, Anda Dinyatakan Lulus Ujian Seleksi!', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade900)),
                    const SizedBox(height: 6),
                    Text('Total Nilai Kelulusan Akhir Anda: ${hasil.totalNilai ?? 0} Poin', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineCard(dynamic mhs) {
    bool isFormDone = mhs != null && (mhs.profileCompleted ?? false) && (mhs.orangtuaCompleted ?? false) && (mhs.documentsCompleted ?? false);
    String status = mhs?.status ?? "Pendaftar Baru";

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AGENDA PMB AKTIF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 1)),
            const SizedBox(height: 20),
            _buildTimelineItem('Pendaftaran Akun Baru', 'Pembuatan user pendaftar', isDone: true),
            _buildTimelineItem('Pengisian Formulir Mandiri', 'Lengkapi biodata & berkas digital', isDone: isFormDone, isActive: !isFormDone),
            _buildTimelineItem('Ujian Seleksi & Wawancara', 'Tes membaca Al-Qur\'an via Zoom', isDone: status == "Lulus" || status == "Tidak Lulus", isActive: status == "Terverifikasi"),
            _buildTimelineItem('Pengumuman Hasil Akhir', 'Kelulusan beasiswa ajaran baru', isDone: status == "Lulus", isActive: status == "Lulus" || status == "Tidak Lulus"),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpCard() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: Colors.amber.shade50, radius: 24, child: const Icon(Icons.support_agent, color: Colors.amber, size: 28)),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Butuh Bantuan?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 2),
                  Text('Hubungi Admin Panitia via WhatsApp (0855-4518-7941) jika mengalami kendala sistem.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String title, String subtitle, {bool isDone = false, bool isActive = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              isDone ? Icons.check_circle : (isActive ? Icons.radio_button_checked : Icons.circle_outlined),
              color: isDone ? Colors.green : (isActive ? Colors.green : Colors.grey.shade400),
              size: 20,
            ),
            Container(width: 2, height: 35, color: Colors.grey.shade200),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isActive ? Colors.green.shade800 : (isDone ? Colors.black87 : Colors.grey))),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
        )
      ],
    );
  }
}