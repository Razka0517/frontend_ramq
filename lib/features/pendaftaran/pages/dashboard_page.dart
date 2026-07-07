import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../data/models/mahasantri_model.dart';
import '../../../core/network/api_service.dart';
import '../../landing/presentation/pages/landing_page.dart';
import 'formulir_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_messaging/firebase_messaging.dart';


class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    
    // Ambil FCM Token bray (opsional, jika sewaktu-waktu mau dikirim personal via Laravel)
    FirebaseMessaging.instance.getToken().then((token) {
      print("FCM Token Mahasantri: $token");
    });

    // LISTENER FOREGROUND: Menangkap pesan masuk ketika aplikasi LAGI DIBUKA bray!
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      if (notification != null) {
        // 1. Munculkan snackbar pemberitahuan ramah bray
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green.shade700,
            duration: const Duration(seconds: 5),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  notification.title ?? 'Informasi Baru bray', 
                  style: const TextStyle(fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 2),
                Text(notification.body ?? ''),
              ],
            ),
          ),
        );

        // 2. TRICK JITU: Langsung panggil setState untuk otomatis merefresh dashboard
        // Jadi mahasantri gak perlu pull-to-refresh lagi bray, datanya langsung terupdate otomatis!
        setState(() {});
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        title: const Text('Portal PMB Ma\'had Rafifah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                  // BERSIHKAN: Mengganti teks "backend menyala" bray[cite: 1]
                  const Text(
                    'Koneksi terputus.\nSilakan periksa jaringan internet Anda atau coba beberapa saat lagi.',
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
          
          // Ambil list berkas dari model (bisa disesuaikan dengan penamaan property di berkas_model kamu bray)
          final List<dynamic>? berkas = statusModel?.berkas;

          // Antisipasi jika data mahasantri masih kosong/baru registrasi awal
          String namaUser = mhs?.namaLengkap ?? 'Mahasantri';

          // FIX REFRESH: Ditambahkan RefreshIndicator supaya swipe-down otomatis hit ulang API getStatusPendaftaran()
          return RefreshIndicator(
            color: Colors.green.shade700,
            onRefresh: () async {
              setState(() {});
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(), // Memaksa agar layout bisa selalu di-scroll/pull meski konten sedikit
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
                              _buildStatusCard(mhs, berkas),
                              const SizedBox(height: 24),
                              _buildDynamicActionCard(context, mhs, jadwal, hasil, berkas),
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
                                    _buildStatusCard(mhs, berkas),
                                    const SizedBox(height: 24),
                                    _buildDynamicActionCard(context, mhs, jadwal, hasil, berkas),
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

  Widget _buildStatusCard(dynamic mhs, List<dynamic>? berkas) {
    double progress = 0.25;
    Color statusColor = Colors.orange;
    String keterangan = "Lengkapi biodata dan berkas pendaftaran wajib agar panitia bisa melakukan proses verifikasi dokumen.";
    String currentStatus = "Pendaftar Baru";

    // Cek apakah ada berkas yang ditolak
    final berkasDitolak = berkas?.where((b) => b.statusVerifikasi == "ditolak").toList() ?? [];

    if (mhs != null) {
      currentStatus = mhs.status ?? "Pendaftar Baru";
      bool isAllFormDone = (mhs.profileCompleted ?? false) && (mhs.orangtuaCompleted ?? false) && (mhs.documentsCompleted ?? false);
      
      if (isAllFormDone) {
        progress = 0.50;
        keterangan = "Berkas pendaftaran Anda telah lengkap tersimpan di sistem. Menunggu panitia melakukan pengecekan berkas.";
      }

      // Jika ada berkas ditolak, ubah keterangan progress card
      if (berkasDitolak.isNotEmpty) {
        progress = 0.35;
        statusColor = Colors.red.shade700;
        keterangan = "Ada ${berkasDitolak.length} berkas yang ditolak oleh panitia. Silakan periksa catatan revisi di bawah dan unggah ulang berkas yang benar.";
        currentStatus = "Perbaikan Berkas";
      } else if (currentStatus == "Terverifikasi") {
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
                      Text(keterangan, style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.3)),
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

  Widget _buildDynamicActionCard(BuildContext context, dynamic mhs, dynamic jadwal, dynamic hasil, List<dynamic>? berkas) {
    bool isAllFormDone = mhs != null && (mhs.profileCompleted ?? false) && (mhs.orangtuaCompleted ?? false) && (mhs.documentsCompleted ?? false);
    
    // Filter berkas yang berstatus ditolak
    final berkasDitolak = berkas?.where((b) => b.statusVerifikasi == "ditolak").toList() ?? [];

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
            
            // 1. KONDISI JIKA ADA BERKAS YANG DITOLAK
            if (berkasDitolak.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                // FIX: Mengubah BorderSide menjadi Border.all
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.gpp_bad_rounded, color: Colors.red.shade700),
                        const SizedBox(width: 12),
                        Text('Revisi Dokumen Diperlukan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red.shade900)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Panitia menolak dokumen Anda karena belum sesuai kriteria. Berikut daftar dokumen salah beserta catatannya:', style: TextStyle(fontSize: 12, color: Colors.black87)),
                    const SizedBox(height: 8),
                    // FIX: Menghapus .toList() di akhir .map() karena sudah menggunakan spread operator (...)
                    ...berkasDitolak.map((b) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.arrow_right_rounded, size: 20, color: Colors.black54),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 13, color: Colors.black87),
                                children: [
                                  TextSpan(text: '${b.tipeBerkas}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  TextSpan(text: b.catatanRevisi ?? 'Tidak ada catatan spesifik.', style: TextStyle(color: Colors.red.shade900, fontStyle: FontStyle.italic)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FormulirPage())).then((_) => setState(() {})),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: const Text('Re-upload / Perbaiki Berkas Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
                      ),
                    )
                  ],
                ),
              ),
            ]
            // 2. KONDISI JIKA FORMULIR BELUM SELESAI SAMA SEKALI
            else if (!isAllFormDone) ...[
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
            ] 
           // 3. KONDISI JIKA FORMULIR SELESAI & MENUNGGU ANTRIAN REVIEW VALIDATOR
            else if (mhs.status == "Pendaftar Baru" && isAllFormDone) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.shade300)),
                child: Row(
                  children: const [
                    Icon(Icons.hourglass_empty_rounded, color: Colors.amber),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Status: MENUNGGU REVIEW\nFormulir terkirim! Data Anda sedang dalam antrean review oleh tim validator administrasi.', 
                        style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.3)
                      )
                    ),
                  ],
                ),
              ),
            ]
            // 4. KONDISI JIKA BERKAS TERVERIFIKASI & MENUNGGU/MELAKUKAN UJIAN ZOOM
            else if (mhs.status == "Terverifikasi") ...[
              // 1. JIKA JADWAL BELUM DIBUAT SAMA SEKALI OLEH PANITIA
              if (jadwal == null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)),
                  child: Row(
                    children: [
                      Icon(Icons.hourglass_top_rounded, color: Colors.blue.shade800),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Berkas Anda telah Terverifikasi! Mohon menunggu panitia mengunggah jadwal resmi ujian seleksi wawancara Anda.',
                          style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ] 
              // 2. JIKA JADWAL SUDAH ADA TAPI BELUM DI-ACC KETUA PANITIA (Status bukan 'Disetujui') bray
              else if (jadwal.statusJadwal != "Disetujui") ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.shade300)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lock_clock_rounded, color: Colors.amber.shade900),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Jadwal Menunggu Persetujuan',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber.shade900, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.amber),
                      const Text(
                        'Jadwal tes anda sudah dibuat oleh panitia, namun sedang menunggu persetujuan dari Ketua Panitia. Detail jam pelaksanaan dan Link Zoom akan muncul secara otomatis setelah disetujui.',
                        style: TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ] 
              // 3. JIKA JADWAL SUDAH DI-ACC KETUA PANITIA (statusJadwal == "Disetujui") bray
              else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.shade200)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.video_call, color: Colors.blue.shade800),
                          const SizedBox(width: 8),
                          Text('Jadwal Ujian Tes', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade900, fontSize: 15)),
                        ],
                      ),
                      const Divider(),
                      Text('Tanggal: ${jadwal.tanggal ?? "-"}', style: const TextStyle(fontWeight: FontWeight.w500)),
                      Text('Waktu  : ${jadwal.jam ?? "-"} WIB', style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            if (jadwal.linkZoom != null && jadwal.linkZoom!.isNotEmpty) {
                              final Uri url = Uri.parse(jadwal.linkZoom!);
                              // Meluncurkan link URL eksternal langsung menuju browser/aplikasi Zoom hp mahasantri
                              if (await canLaunchUrl(url)) {
                                await launchUrl(url, mode: LaunchMode.externalApplication);
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Gagal membuka link Zoom. Pastikan aplikasi browser atau Zoom terinstal.')),
                                  );
                                }
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Link Zoom belum siap atau kosong bray.')),
                              );
                            }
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
            ]
            // 5. KONDISI JIKA MAHASANTRI DINYATAKAN LULUS & ADA SURAT KELULUSAN
            else if (mhs.status == "Lulus" && hasil != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade200)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.verified_rounded, color: Colors.green.shade700, size: 28),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Selamat, Anda Dinyatakan Lulus Seleksi!', 
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade900, fontSize: 16)
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text('Total Nilai Kelulusan Akhir Anda: ${hasil.totalNilai ?? 0} Poin', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
                    const SizedBox(height: 8),
                    const Text('Surat Keterangan Kelulusan resmi Anda telah diterbitkan oleh panitia Ma\'had Rafifah.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    const SizedBox(height: 16),
                    
                    // FIX FILTER: Tombol unduh PDF hanya dirender jika fileUrl dari Laravel tersedia bray!
                   if (hasil.fileUrl != null && hasil.fileUrl!.isNotEmpty) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            // TENTUKAN CELAH: Jika URL mengandung tanda belum terbit atau response JSON dari Laravel bray
                            // Sesuai respons API kamu yang ngasih tahu belum diterbitkan bray
                            if (hasil.fileUrl!.contains('belum_diterbitkan') || 
                                hasil.fileUrl!.endsWith('.json') || 
                                hasil.fileUrl! == "#") {
                              
                              // LANGSUNG MUNCULIN MODAL DI DALAM APLIKASI BRAY!
                              _showBelumDiterbitkanModal(context);
                              
                            } else {
                              // Jika URL-nya valid beneran PDF asli, baru gasspol lempar ke browser bray
                              final Uri url = Uri.parse(hasil.fileUrl!);
                              if (await canLaunchUrl(url)) {
                                await launchUrl(url, mode: LaunchMode.externalApplication);
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Gagal membuka PDF. Pastikan browser terinstal.')),
                                  );
                                }
                              }
                            }
                          },
                          icon: const Icon(Icons.picture_as_pdf_rounded),
                          label: const Text('Unduh Surat Keterangan Kelulusan', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                        ),
                      ),
                    ] else ...[
                      // Tampilan jika status Lulus tapi PDF Surat Kelulusan belum di-upload panitia
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                        child: const Row(
                          children: [
                            Icon(Icons.info_outline, size: 18, color: Colors.black54),
                            SizedBox(width: 8),
                            Expanded(child: Text('Surat keterangan digital (PDF) sedang diproses / belum di-upload oleh panitia.', style: TextStyle(fontSize: 12, color: Colors.black54))),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ]
            // 6. KONDISI JIKA MAHASANTRI TIDAK LULUS
            else if (mhs.status == "Tidak Lulus") ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hasil Seleksi Penerimaan Hasil Akhir', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade900)),
                    const SizedBox(height: 6),
                    const Text('Tetap Semangat! Mohon maaf Anda belum lolos ujian seleksi Ma\'had Rafifah periode gelombang ini. Terima kasih atas partisipasi Anda.', style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4)),
                    
                    // FILTER: Jika panitia juga mengunggah PDF surat penolakan / keputusan resmi untuk status Tidak Lulus bray
                    if (hasil != null && hasil.fileUrl != null && hasil.fileUrl!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final Uri url = Uri.parse(hasil.fileUrl!);
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url, mode: LaunchMode.externalApplication);
                            }
                          },
                          icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
                          label: Text('Unduh Surat Keputusan Resmi', style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.red.shade300)),
                        ),
                      ),
                    ]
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
  // Fungsi pemanggil modal dialog kustom ramah lingkungan bray
  void _showBelumDiterbitkanModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.amber.shade50,
                  child: Icon(Icons.picture_as_pdf_outlined, color: Colors.amber.shade700, size: 36),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Surat Sedang Diproses',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Surat Keputusan (SK) kelulusan digital Anda sedang dalam proses tanda tangan elektronik oleh Ketua Panitia Ma\'had.\n\nSilakan cek kembali dasbor Anda secara berkala beberapa saat lagi ya bray!',
                  style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Siap, Paham bray!', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}