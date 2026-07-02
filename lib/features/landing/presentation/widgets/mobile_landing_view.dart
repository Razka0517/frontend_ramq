import 'package:flutter/material.dart';
import 'custom_navbar.dart';
import 'hero_slideshow.dart';

class MobileLandingView extends StatelessWidget {
  final GlobalKey berandaKey;
  final GlobalKey tentangKey;
  final GlobalKey visiMisiKey;
  final GlobalKey programKey;
  final GlobalKey fasilitasKey;
  final GlobalKey alurPendaftaranKey;
  final GlobalKey galeriKey;

  const MobileLandingView({
    super.key,
    required this.berandaKey,
    required this.tentangKey,
    required this.visiMisiKey,
    required this.programKey,
    required this.fasilitasKey,
    required this.alurPendaftaranKey,
    required this.galeriKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo_kecil.png',
              height: 30,
              errorBuilder: (c, e, s) =>
                  const Icon(Icons.mosque, color: Colors.green),
            ),
            const SizedBox(width: 8),
            const Text(
              "Ma'had Rafifah",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
      drawer: CustomNavbar.mobileDrawer(
        context,
        berandaKey: berandaKey,
        tentangKey: tentangKey,
        visiMisiKey: visiMisiKey,
        programKey: programKey,
        fasilitasKey: fasilitasKey,
        alurPendaftaranKey: alurPendaftaranKey,
        galeriKey: galeriKey,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. HERO SECTION MOBILE
            Container(
              key: berandaKey,
              height: 400,
              child: HeroSlideshow(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade600.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'PENERIMAAN SANTRI BARU',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Membangun Generasi Qur'ani",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () =>
                              CustomNavbar.scrollToSection(programKey),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(
                              color: Colors.white,
                              width: 1.5,
                            ),
                          ),
                          child: const Text(
                            'Pelajari Program',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 2. TENTANG SECTION MOBILE
            Container(
              key: tentangKey,
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TENTANG KAMI",
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Mewujudkan Impian Menjadi Penjaga Al-Qur'an",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/tentang.jpg',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Ma'had Rafifah Andalusia MQ hadir sebagai lembaga pendidikan gratis berbasis beasiswa penuh yang berdedikasi tinggi melahirkan generasi penghafal Al-Qur'an yang mutqin, mandiri, serta berakhlak karimah.",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // 3. VISI MISI SECTION MOBILE
            Container(
              key: visiMisiKey,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 32.0,
              ),
              color: const Color(0xFFF8FAFC),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Visi & Misi",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 60,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF10B981,
                          ), // Pengganti warna emerald biar gak merah
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // KARTU VISI
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF059669), Color(0xFF10B981)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF10B981,
                          ).withOpacity(0.3), // Bayangan hijau halus
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "VISI",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Mencetak generasi Qur'ani yang berjiwa Da'i.",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // KARTU MISI
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFF3B82F6,
                          ).withOpacity(0.25), // Bayangan biru halus
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "MISI",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Mencetak guru Al-Qur'an, Da'i terampil, dan pemimpin yang sholeh.",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 4. PROGRAM SECTION MOBILE
            Container(
              key: programKey,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Column(
                children: [
                  Text(
                    'Program Pendidikan',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _MobileFeatureCard(
                    icon: Icons.menu_book,
                    title: 'Dirosah Islamiyyah',
                    desc:
                        'Pembelajaran agama intensif meliputi Aqidah, Fiqih, dan Akhlak.',
                  ),
                  const SizedBox(height: 12),
                  const _MobileFeatureCard(
                    icon: Icons.volunteer_activism,
                    title: "Tahfidz Al-Qur'an",
                    desc:
                        "Program intensif menghafal Al-Qur'an dengan metode talaqqi dan tasmi'.",
                    isHighlighted: true,
                  ),
                  const SizedBox(height: 12),
                  const _MobileFeatureCard(
                    icon: Icons.school,
                    title: 'Akademik Umum',
                    desc:
                        'Pendidikan formal setingkat SMA/MA yang terintegrasi.',
                  ),
                ],
              ),
            ),

            // 5. FASILITAS SECTION MOBILE
            Container(
              key: fasilitasKey,
              width: double.infinity,
              color: Colors.green.shade50,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  Text(
                    'FASILITAS TERBAIK',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Beasiswa Full 100%',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _MobileFacilityItem(
                    icon: Icons.mosque,
                    title: 'Masjid Luas',
                    desc: 'Pusat ibadah nyaman.',
                  ),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(
                    icon: Icons.apartment,
                    title: 'Asrama Kondusif',
                    desc: 'Bersih & terpantau 24 jam.',
                  ),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(
                    icon: Icons.import_contacts,
                    title: 'Kitab & Modul',
                    desc: 'Referensi belajar lengkap.',
                  ),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(
                    icon: Icons.restaurant,
                    title: 'Makan 3x Sehari',
                    desc: 'Gizi seimbang & higienis.',
                  ),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(
                    icon: Icons.checkroom,
                    title: 'Seragam Santri',
                    desc: 'Identitas almamater.',
                  ),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(
                    icon: Icons.sports_basketball,
                    title: 'Ekstrakurikuler',
                    desc: 'Pengembangan bakat.',
                  ),
                ],
              ),
            ),

            // 6. ALUR PENDAFTARAN SECTION MOBILE
            Container(
              key: alurPendaftaranKey,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 32.0,
              ),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Alur Pendaftaran",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 60,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Langkah 1
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            "1",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Registrasi Akun",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Daftar melalui sistem PMB Online.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Langkah 2
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            "2",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Isi Biodata",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Lengkapi formulir diri dan orang tua.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Langkah 3 (UPDATE: Sudah ditambah Surat Izin & Keterangan Sehat)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Colors.purple,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            "3",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Unggah Berkas",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Siapkan scan KTP, KK, Ijazah, Surat Izin Orang Tua, dan Foto Diri.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Langkah 4
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            "4",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Tes & Wawancara",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Seleksi baca Qur'an dan interview.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 7. GALERI SECTION MOBILE
            Container(
              key: galeriKey,
              padding: const EdgeInsets.all(24),
              color: Colors.grey.shade50,
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    "GALERI KEGIATAN",
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/galeri1.jpg',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/galeri2.jpg',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/galeri3.jpg',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/galeri4.jpg',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),

            // 6. FOOTER MOBILE
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 40.0,
              ),
              color: Colors.green.shade900,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PROFIL & ALAMAT
                  const Text(
                    "Ma'had Rafifah Andalusia MQ",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: Colors.green.shade300,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "Jl. Cijayanti No.45 RT/RW 06/02,\nDesa Cijayanti, Kec. Babakan Madang,\nKabupaten Bogor, Jawa Barat",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // KONTAK KAMI
                  const Text(
                    "Kontak Kami",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.phone_android_rounded,
                        color: Colors.green.shade300,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "0855-4518-7941",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.link_rounded,
                        color: Colors.green.shade300,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "bit.ly/PMBramq2025",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // MEDIA SOSIAL
                  const Text(
                    "Media Sosial",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.green.shade300,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "@rafifah_andalusiamq",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.facebook_rounded,
                        color: Colors.green.shade300,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "@rafifah_andalusiamq",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.music_note_rounded,
                        color: Colors.green.shade300,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "@mediaramq",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                  Divider(color: Colors.green.shade800, thickness: 1),
                  const SizedBox(height: 20),

                  // HAK CIPTA
                  const Center(
                    child: Text(
                      "© 2026 Ma'had Rafifah Andalusia MQ.\nSemua Hak Dilindungi.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final bool isHighlighted;
  const _MobileFeatureCard({
    required this.icon,
    required this.title,
    required this.desc,
    this.isHighlighted = false,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: isHighlighted
            ? [
                const BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green.shade600, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MobileFacilityItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _MobileFacilityItem({
    required this.icon,
    required this.title,
    required this.desc,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.green.shade50,
            child: Icon(icon, color: Colors.green.shade600, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
