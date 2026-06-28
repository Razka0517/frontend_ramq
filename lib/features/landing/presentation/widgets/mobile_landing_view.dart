import 'package:flutter/material.dart';
import 'custom_navbar.dart';
import 'hero_slideshow.dart';

class MobileLandingView extends StatelessWidget {
  final GlobalKey berandaKey;
  final GlobalKey tentangKey;
  final GlobalKey programKey;
  final GlobalKey fasilitasKey;
  final GlobalKey galeriKey;

  const MobileLandingView({
    super.key,
    required this.berandaKey,
    required this.tentangKey,
    required this.programKey,
    required this.fasilitasKey,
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
            Image.asset('assets/images/logo_kecil.png', height: 30, errorBuilder: (c, e, s) => const Icon(Icons.mosque, color: Colors.green)),
            const SizedBox(width: 8),
            const Text("Ma'had Rafifah", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 14)),
          ],
        ),
      ),
      drawer: CustomNavbar.mobileDrawer(
        context,
        berandaKey: berandaKey,
        tentangKey: tentangKey,
        programKey: programKey,
        fasilitasKey: fasilitasKey,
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
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green.shade600.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(20)),
                        child: const Text('PENERIMAAN SANTRI BARU', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                      ),
                      const SizedBox(height: 16),
                      const Text("Membangun Generasi Qur'ani", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => CustomNavbar.scrollToSection(programKey),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), side: const BorderSide(color: Colors.white, width: 1.5)),
                          child: const Text('Pelajari Program', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                  Text("TENTANG KAMI", style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  const Text("Mewujudkan Impian Menjadi Penjaga Al-Qur'an", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset('assets/images/tentang.jpg', height: 200, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c,e,s)=>Container(color:Colors.grey)),
                  ),
                  const SizedBox(height: 16),
                  const Text("Ma'had Rafifah Andalusia MQ hadir sebagai lembaga pendidikan gratis berbasis beasiswa penuh yang berdedikasi tinggi melahirkan generasi penghafal Al-Qur'an yang mutqin, mandiri, serta berakhlak karimah.", style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.5)),
                ],
              ),
            ),

            // 3. PROGRAM SECTION MOBILE
            Container(
              key: programKey,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Column(
                children: [
                  Text('Program Pendidikan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                  const SizedBox(height: 20),
                  const _MobileFeatureCard(icon: Icons.menu_book, title: 'Dirosah Islamiyyah', desc: 'Pembelajaran agama intensif meliputi Aqidah, Fiqih, dan Akhlak.'),
                  const SizedBox(height: 12),
                  const _MobileFeatureCard(icon: Icons.volunteer_activism, title: "Tahfidz Al-Qur'an", desc: "Program intensif menghafal Al-Qur'an dengan metode talaqqi dan tasmi'.", isHighlighted: true),
                  const SizedBox(height: 12),
                  const _MobileFeatureCard(icon: Icons.school, title: 'Akademik Umum', desc: 'Pendidikan formal setingkat SMA/MA yang terintegrasi.'),
                ],
              ),
            ),

            // 4. FASILITAS SECTION MOBILE
            Container(
              key: fasilitasKey,
              width: double.infinity,
              color: Colors.green.shade50,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              child: Column(
                children: [
                  Text('FASILITAS TERBAIK', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 8),
                  const Text('Beasiswa Full 100%', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 24),
                  const _MobileFacilityItem(icon: Icons.mosque, title: 'Masjid Luas', desc: 'Pusat ibadah nyaman.'),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(icon: Icons.apartment, title: 'Asrama Kondusif', desc: 'Bersih & terpantau 24 jam.'),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(icon: Icons.import_contacts, title: 'Kitab & Modul', desc: 'Referensi belajar lengkap.'),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(icon: Icons.restaurant, title: 'Makan 3x Sehari', desc: 'Gizi seimbang & higienis.'),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(icon: Icons.checkroom, title: 'Seragam Santri', desc: 'Identitas almamater.'),
                  const SizedBox(height: 8),
                  const _MobileFacilityItem(icon: Icons.sports_basketball, title: 'Ekstrakurikuler', desc: 'Pengembangan bakat.'),
                ],
              ),
            ),

            // 5. GALERI SECTION MOBILE
            Container(
              key: galeriKey,
              padding: const EdgeInsets.all(24),
              color: Colors.grey.shade50,
              width: double.infinity,
              child: Column(
                children: [
                  Text("GALERI KEGIATAN", style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/images/galeri1.jpg', height: 180, width: double.infinity, fit: BoxFit.cover)),
                  const SizedBox(height: 12),
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/images/galeri2.jpg', height: 180, width: double.infinity, fit: BoxFit.cover)),
                  const SizedBox(height: 12),
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/images/galeri3.jpg', height: 180, width: double.infinity, fit: BoxFit.cover)),
                  const SizedBox(height: 12),
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/images/galeri4.jpg', height: 180, width: double.infinity, fit: BoxFit.cover)),
                ],
              ),
            ),

            // 6. FOOTER MOBILE
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: Colors.green.shade900,
              child: const Column(
                children: [
                  Text("Ma'had Rafifah Andalusia MQ", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('Jl. Cijayanti No.45, Babakan Madang, Kab. Bogor', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _MobileFeatureCard extends StatelessWidget {
  final IconData icon; final String title; final String desc; final bool isHighlighted;
  const _MobileFeatureCard({required this.icon, required this.title, required this.desc, this.isHighlighted = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200), boxShadow: isHighlighted ? [const BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))] : []),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: Colors.green.shade600, size: 24),
          const SizedBox(height: 8), Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 4), Text(desc, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );
  }
}

class _MobileFacilityItem extends StatelessWidget {
  final IconData icon; final String title; final String desc;
  const _MobileFacilityItem({required this.icon, required this.title, required this.desc});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Row(children: [
          CircleAvatar(backgroundColor: Colors.green.shade50, child: Icon(icon, color: Colors.green.shade600, size: 20)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)), Text(desc, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ]))
      ]),
    );
  }
}