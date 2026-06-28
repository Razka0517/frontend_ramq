import 'package:flutter/material.dart';
import 'custom_navbar.dart';
import 'hero_slideshow.dart';

class DesktopLandingView extends StatelessWidget {
  final GlobalKey berandaKey;
  final GlobalKey tentangKey;
  final GlobalKey programKey;
  final GlobalKey fasilitasKey;
  final GlobalKey galeriKey;

  const DesktopLandingView({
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
      appBar: CustomNavbar.desktopAppBar(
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
            // 1. HERO SECTION
            Container(
              key: berandaKey,
              height: 550,
              child: HeroSlideshow(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(color: Colors.green.shade600.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(20)),
                        child: const Text('PENERIMAAN SANTRI BARU 2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      const SizedBox(height: 24),
                      const Text("Membangun Generasi Qur'ani & Berkarakter", style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      const Text("Pendidikan Tahfiz Al-Qur'an Berbasis Beasiswa Penuh di Ma'had Rafifah", style: TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 30),
                      OutlinedButton(
                        onPressed: () => CustomNavbar.scrollToSection(programKey),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20), side: const BorderSide(color: Colors.white, width: 1.5)),
                        child: const Text('Pelajari Program Pendidikan', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                ),
              ),
            ),

            // 2. TENTANG SECTION (Langsung di bodi utama agar Key terbaca sempurna)
            Container(
              key: tentangKey,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
              color: Colors.white,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("TENTANG KAMI", style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            const SizedBox(height: 12),
                            const Text("Mewujudkan Impian Menjadi Penjaga Al-Qur'an", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
                            const SizedBox(height: 16),
                            const Text("Ma'had Rafifah Andalusia MQ hadir sebagai lembaga pendidikan gratis berbasis beasiswa penuh yang berdedikasi tinggi melahirkan generasi penghafal Al-Qur'an yang mutqin, mandiri, serta berakhlak karimah.", style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.6)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 50),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset('assets/images/tentang.jpg', height: 300, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey.shade200, height: 300)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. PROGRAM SECTION 
            Container(
              key: programKey,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
              color: Colors.white,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    children: [
                      Text('Program Pendidikan', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                      const SizedBox(height: 40),
                      Row(
                        children: const [
                          Expanded(child: _FeatureCard(icon: Icons.menu_book, title: 'Dirosah Islamiyyah', desc: 'Pembelajaran agama intensif meliputi Aqidah, Fiqih, dan Akhlak untuk membentuk karakter Islami.')),
                          SizedBox(width: 20),
                          Expanded(child: _FeatureCard(icon: Icons.volunteer_activism, title: "Tahfidz Al-Qur'an", desc: "Program intensif menghafal Al-Qur'an dengan metode talaqqi dan tasmi' yang terstruktur.", isHighlighted: true)),
                          SizedBox(width: 20),
                          Expanded(child: _FeatureCard(icon: Icons.school, title: 'Akademik Umum', desc: 'Pendidikan formal setingkat SMA/MA yang terintegrasi dengan nilai-nilai kepesantrenan.')),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),

            // 4. FASILITAS SECTION
            Container(
              key: fasilitasKey,
              width: double.infinity,
              color: Colors.green.shade50,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    children: [
                      Text('FASILITAS TERBAIK', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      const Text('Beasiswa Full 100%', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 40),
                      Wrap(
                        spacing: 20, runSpacing: 20, alignment: WrapAlignment.center,
                        children: const [
                          _FacilityItem(icon: Icons.mosque, title: 'Masjid Luas', desc: 'Pusat ibadah nyaman.'),
                          _FacilityItem(icon: Icons.apartment, title: 'Asrama Kondusif', desc: 'Bersih & terpantau 24 jam.'),
                          _FacilityItem(icon: Icons.import_contacts, title: 'Kitab & Modul', desc: 'Referensi belajar lengkap.'),
                          _FacilityItem(icon: Icons.restaurant, title: 'Makan 3x Sehari', desc: 'Gizi seimbang & higienis.'),
                          _FacilityItem(icon: Icons.checkroom, title: 'Seragam Santri', desc: 'Identitas resmi almamater.'),
                          _FacilityItem(icon: Icons.sports_basketball, title: 'Ekstrakurikuler', desc: 'Pengembangan minat bakat.'),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),

            // 5. GALERI SECTION 4 FOTO UTUH
            Container(
              key: galeriKey,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
              color: Colors.grey.shade50,
              width: double.infinity,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    children: [
                      Text("GALERI KEGIATAN", style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(height: 8),
                      const Text("Aktivitas & Kreativitas Santri", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 35),
                      Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/galeri1.jpg', height: 240, fit: BoxFit.cover, errorBuilder: (c,e,s)=>Container(color:Colors.grey, height:240)))),
                              const SizedBox(width: 20),
                              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/galeri2.jpg', height: 240, fit: BoxFit.cover, errorBuilder: (c,e,s)=>Container(color:Colors.grey, height:240)))),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/galeri3.jpg', height: 240, fit: BoxFit.cover, errorBuilder: (c,e,s)=>Container(color:Colors.grey, height:240)))),
                              const SizedBox(width: 20),
                              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset('assets/images/galeri4.jpg', height: 240, fit: BoxFit.cover, errorBuilder: (c,e,s)=>Container(color:Colors.grey, height:240)))),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 6. FOOTER SECTION
            Container(
              padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 40),
              color: Colors.green.shade900,
              width: double.infinity,
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    children: [
                      const Text("Ma'had Rafifah Andalusia MQ", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      const Divider(color: Colors.white24, height: 40),
                      const Text('Jl. Cijayanti No.45 RT/RW 06/02, Desa Cijayanti, Kec. Babakan Madang, Kab. Bogor', style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 8),
                      const Text('0855-4518-7941  |  © 2026 Ma\'had Rafifah Andalusia MQ', style: TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon; final String title; final String desc; final bool isHighlighted;
  const _FeatureCard({required this.icon, required this.title, required this.desc, this.isHighlighted = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200), boxShadow: isHighlighted ? [const BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))] : []),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: Colors.green.shade600, size: 30)),
          const SizedBox(height: 16), Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)), const SizedBox(height: 8), Text(desc, style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.4)),
      ]),
    );
  }
}

class _FacilityItem extends StatelessWidget {
  final IconData icon; final String title; final String desc;
  const _FacilityItem({required this.icon, required this.title, required this.desc});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Row(children: [
          CircleAvatar(backgroundColor: Colors.green.shade50, child: Icon(icon, color: Colors.green.shade600)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)), Text(desc, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ]))
      ]),
    );
  }
}