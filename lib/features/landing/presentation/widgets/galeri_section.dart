import 'package:flutter/material.dart';

class GaleriSection extends StatelessWidget {
  // Constructor wajib menerima key agar navbar bisa mendeteksi koordinat scroll
  const GaleriSection({super.key});

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 700;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 60, horizontal: isMobile ? 20 : 40),
      color: Colors.grey.shade50,
      width: double.infinity,
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Text(
                "GALERI KEGIATAN",
                style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 13),
              ),
              const SizedBox(height: 8),
              const Text(
                "Aktivitas & Kreativitas Santri",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 35),
              
              // LAYOUT GRID 4 GAMBAR LOKAL ASSET
              isMobile
                  ? Column(
                      children: [
                        _buildLocalImage('assets/images/galeri1.jpg'),
                        const SizedBox(height: 16),
                        _buildLocalImage('assets/images/galeri2.jpg'),
                        const SizedBox(height: 16),
                        _buildLocalImage('assets/images/galeri3.jpg'),
                        const SizedBox(height: 16),
                        _buildLocalImage('assets/images/galeri4.jpg'),
                      ],
                    )
                  : Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: _buildLocalImage('assets/images/galeri1.jpg')),
                            const SizedBox(width: 20),
                            Expanded(child: _buildLocalImage('assets/images/galeri2.jpg')),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(child: _buildLocalImage('assets/images/galeri3.jpg')),
                            const SizedBox(width: 20),
                            Expanded(child: _buildLocalImage('assets/images/galeri4.jpg')),
                          ],
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocalImage(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        path,
        height: 240,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Colors.grey.shade300,
          height: 240,
          child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 36),
        ),
      ),
    );
  }
}