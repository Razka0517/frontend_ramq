import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:frontend_ta/features/auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../pendaftaran/pages/register_page.dart';
import '../../../pendaftaran/pages/dashboard_page.dart';

class CustomNavbar {
  // FIX ERROR: Fungsi scroll dibikin murni cuma buat scroll aja, tanpa ngecek Scaffold
  static void scrollToSection(GlobalKey key) {
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  // ==========================================
  // NAVBAR DESKTOP / WEB
  // ==========================================
  static PreferredSizeWidget desktopAppBar(
    BuildContext context, {
    required GlobalKey berandaKey,
    required GlobalKey tentangKey,
    required GlobalKey visiMisiKey,
    required GlobalKey programKey,
    required GlobalKey fasilitasKey,
    required GlobalKey alurPendaftaranKey,
    required GlobalKey galeriKey,
  }) {
    final authProvider = context.watch<AuthProvider>();
    bool isLoggedIn = authProvider.isLoggedIn;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      title: Row(
        children: [
          Image.asset(
            'assets/images/logo_kecil.png',
            height: 40,
            errorBuilder: (c, e, s) =>
                const Icon(Icons.mosque, color: Colors.green, size: 32),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Ma'had Rafifah",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                  fontSize: 16,
                ),
              ),
              Text(
                "ANDALUSIA MQ",
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        _navAction('Beranda', () => scrollToSection(berandaKey)),
        _navAction('Tentang', () => scrollToSection(tentangKey)),
        _navAction('Program', () => scrollToSection(programKey)),
        _navAction('Fasilitas', () => scrollToSection(fasilitasKey)),
        _navAction('Galeri', () => scrollToSection(galeriKey)),
        _navAction('PMB', () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegisterPage()),
          );
        }),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
          child: isLoggedIn
              ? ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DashboardPage(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.dashboard_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'Dashboard',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                  ),
                )
              : ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.login_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'Login',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                  ),
                ),
        ),
      ],
    );
  }

  // ==========================================
  // DRAWER MOBILE / HP
  // ==========================================
  static Widget mobileDrawer(
    BuildContext context, {
    required GlobalKey berandaKey,
    required GlobalKey tentangKey,
    required GlobalKey visiMisiKey,
    required GlobalKey programKey,
    required GlobalKey fasilitasKey,
    required GlobalKey alurPendaftaranKey,
    required GlobalKey galeriKey,
  }) {
    final authProvider = context.watch<AuthProvider>();
    bool isLoggedIn = authProvider.isLoggedIn;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              image: DecorationImage(
                image: const AssetImage('assets/images/slide1.jpg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.6),
                  BlendMode.darken,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Image.asset(
                  'assets/images/logo_kecil.png',
                  height: 45,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.mosque, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Ma'had Rafifah Andalusia MQ",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // FIX ERROR: Pop (tutup) menu drawer-nya dulu, baru panggil scroll
          _drawerItem(Icons.home, 'Beranda', () {
            Navigator.pop(context);
            scrollToSection(berandaKey);
          }),
          _drawerItem(Icons.info, 'Tentang', () {
            Navigator.pop(context);
            scrollToSection(tentangKey);
          }),
          _drawerItem(Icons.school, 'Program', () {
            Navigator.pop(context);
            scrollToSection(programKey);
          }),
          _drawerItem(Icons.apartment, 'Fasilitas', () {
            Navigator.pop(context);
            scrollToSection(fasilitasKey);
          }),
          _drawerItem(Icons.photo_library, 'Galeri', () {
            Navigator.pop(context);
            scrollToSection(galeriKey);
          }),
          const Divider(),
          _drawerItem(Icons.how_to_reg, 'Pendaftaran PMB', () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RegisterPage()),
            );
          }),
          isLoggedIn
              ? ListTile(
                  leading: const Icon(
                    Icons.dashboard_rounded,
                    color: Colors.orange,
                  ),
                  title: const Text(
                    'Dashboard',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DashboardPage(),
                      ),
                    );
                  },
                )
              : ListTile(
                  leading: const Icon(Icons.login, color: Colors.green),
                  title: const Text(
                    'Login',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  static Widget _navAction(String title, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.black54,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.black54),
      title: Text(title, style: const TextStyle(color: Colors.black87)),
      onTap: onTap,
    );
  }
}
