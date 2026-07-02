import 'package:flutter/material.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../widgets/desktop_landing_view.dart';
import '../widgets/mobile_landing_view.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  // INISIALISASI GLOBAL KEY UNTUK AUTO SCROLL
  final GlobalKey _berandaKey = GlobalKey();
  final GlobalKey _tentangKey = GlobalKey();
  final GlobalKey _visiMisiKey = GlobalKey();
  final GlobalKey _programKey = GlobalKey();
  final GlobalKey _fasilitasKey = GlobalKey();
  final GlobalKey _alurPendaftaranKey = GlobalKey();
  final GlobalKey _galeriKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      // FIX ERROR: Oper semua parameter key yang dibutuhkan ke Desktop View
      desktopBody: DesktopLandingView(
        berandaKey: _berandaKey,
        tentangKey: _tentangKey,
        visiMisiKey: _visiMisiKey,
        programKey: _programKey,
        fasilitasKey: _fasilitasKey,
        alurPendaftaranKey: _alurPendaftaranKey,
        galeriKey: _galeriKey,
      ),
      // FIX ERROR: Oper semua parameter key yang dibutuhkan ke Mobile View
      mobileBody: MobileLandingView(
        berandaKey: _berandaKey,
        tentangKey: _tentangKey,
        visiMisiKey: _visiMisiKey,
        programKey: _programKey,
        fasilitasKey: _fasilitasKey,
        alurPendaftaranKey: _alurPendaftaranKey,
        galeriKey: _galeriKey,
      ),
    );
  }
}
