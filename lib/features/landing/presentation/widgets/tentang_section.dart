import 'package:flutter/material.dart';

class TentangSection extends StatelessWidget {
  // Kita pastikan constructor menerima Key agar auto-scroll navbar bisa mendeteksi koordinatnya
  const TentangSection({super.key});

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 800;

    // KONTEN UTUH ISI TENTANG KAMI
    Widget contentText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "TENTANG KAMI",
          style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 13),
        ),
        const SizedBox(height: 12),
        const Text(
          "Mewujudkan Impian Menjadi Penjaga Al-Qur'an",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87, height: 1.2),
        ),
        const SizedBox(height: 16),
        const Text(
          "Ma'had Rafifah Andalusia MQ hadir sebagai lembaga pendidikan gratis berbasis beasiswa penuh yang berdedikasi tinggi melahirkan generasi penghafal Al-Qur'an yang mutqin, mandiri, serta berakhlak karimah.",
          style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.6),
        ),
        const SizedBox(height: 12),
        const Text(
          "Dengan kurikulum yang memadukan pendidikan tahfidz intensif, pendalaman dirasah islamiyah, serta penguasaan bahasa Arab aktif, kami berkomitmen membentuk dai yang berwawasan luas dan siap mengabdi kepada umat.",
          style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.6),
        ),
      ],
    );

    // FIX ASSET: Menggunakan AssetImage lokal 'assets/images/tentang.jpg'
    Widget contentImage = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        'assets/images/tentang.jpg',
        height: isMobile ? 240 : 340,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey.shade200,
          height: isMobile ? 240 : 340,
          child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.symmetric(vertical: 60, horizontal: isMobile ? 20 : 40),
      color: Colors.white,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: isMobile
              ? Column(
                  children: [
                    contentImage,
                    const SizedBox(height: 24),
                    contentText,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: contentText),
                    const SizedBox(width: 50),
                    Expanded(child: contentImage),
                  ],
                ),
        ),
      ),
    );
  }
}