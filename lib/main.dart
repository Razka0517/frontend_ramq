import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Impor pelindung platform web bray
import 'features/landing/presentation/pages/landing_page.dart';
import 'features/pendaftaran/pages/dashboard_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'firebase_options.dart'; 

// Handler notifikasi saat aplikasi mati atau di background khusus mobile bray
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

void main() async {
  // Wajib dipanggil paling pertama sebelum init async lainnya bray
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Firebase Core membaca konfigurasi otomatis dari FlutterFire CLI bray
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // LOGIKA PROTEKSI: Jalankan fitur notifikasi native HANYA jika dibuka di HP (bukan Web) bray!
  if (!kIsWeb) {
    // Set background handler FCM bray
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Setup channel notifikasi lokal agar pop-up tetap muncul saat aplikasi aktif (Foreground)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'pmb_channel', 
      'Notifikasi PMB',
      description: 'Channel untuk informasi link zoom dan kelulusan bray',
      importance: Importance.high,
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Minta izin notifikasi ke user mobile (Wajib untuk Android 13 ke atas)
    await FirebaseMessaging.instance.requestPermission();

    // Otomatis subscribe ke topik 'mahasantri' sesuai setingan Laravel kemarin bray
    await FirebaseMessaging.instance.subscribeToTopic('mahasantri');
  } else {
    // Jika diakses lewat Web Browser, cukup minta permission standar notif browser bray
    await FirebaseMessaging.instance.requestPermission();
  }

  // Jalankan pengecekan status login bawaan sistem kamu bray
  final authProvider = AuthProvider();
  await authProvider.checkLoginStatus();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return MaterialApp(
      title: 'SIPMB Ma\'had Rafifah Andalusia MQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      // Alur login: jika token ada langsung kunci di dashboard, jika tidak ada ke landing bray
      home: authProvider.isLoggedIn 
           ? const DashboardPage() 
           : const LandingPage(),
    );
  }
}