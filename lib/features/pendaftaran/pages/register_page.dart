import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// PASTIKAN SEPERTI INI (Tanpa huruf s di ujung nama file):
import 'package:frontend_ta/features/auth/presentation/providers/auth_provider.dart';
import '../../auth/presentation/pages/login_page.dart';
import '../../../../core/utils/responsive_layout.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text('Buat Akun Baru', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: ResponsiveLayout(
              mobileBody: _buildFormCard(),
              desktopBody: Container(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: _buildFormContent(),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 650,
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            borderRadius: BorderRadius.only(topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
                            image: DecorationImage(
                              image: AssetImage('assets/images/slide3.jpg'),
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
                              color: Colors.green.shade900.withValues(alpha: 0.6),
                            ),
                            padding: const EdgeInsets.all(32.0),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Mulai Langkah Qur'ani Anda", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                SizedBox(height: 10),
                                Text("Daftarkan diri Anda sekarang untuk mendapatkan kesempatan akses beasiswa pendidikan penuh 100%.", style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _buildFormContent(),
      ),
    );
  }

  Widget _buildFormContent() {
    final authProvider = context.watch<AuthProvider>();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Image.asset(
              'assets/images/logo_lengkap.png',
              height: 85,
              errorBuilder: (c, e, s) => const Icon(Icons.person_add_alt_1_outlined, size: 48, color: Colors.green),
            ),
          ),
          const SizedBox(height: 12),
          const Center(child: Text('Registrasi PMB', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87))),
          const Center(child: Text('Lengkapi form untuk membuat akun pendaftaran baru', style: TextStyle(fontSize: 12, color: Colors.black54), textAlign: TextAlign.center)),
          const SizedBox(height: 24),
          
          const Text('Nama Lengkap', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Nama lengkap pendaftar',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Nama lengkap wajib diisi';
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          const Text('Alamat Email', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'contoh@email.com',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Email wajib diisi';
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          const Text('Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              hintText: 'Minimal 8 karakter',
              prefixIcon: const Icon(Icons.lock_open_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Kata sandi wajib diisi';
              if (value.length < 8) return 'Kata sandi minimal 8 karakter';
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          const Text('Ulangi Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              hintText: 'Masukkan kembali kata sandi',
              prefixIcon: const Icon(Icons.lock_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
              if (value != _passwordController.text) return 'Kata sandi tidak cocok';
              return null;
            },
          ),
          const SizedBox(height: 24),
          
          // FIX ACTION: Hubungkan fungsi register ke provider asli
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: authProvider.isLoading
                  ? null
                  : () async {
                     if (_formKey.currentState!.validate()) {
                       bool success = await context.read<AuthProvider>().register(
                         _nameController.text,
                         _emailController.text,
                         _passwordController.text,
                       );
                       if (!mounted) return;
                       if (success) {
                         ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(backgroundColor: Colors.green, content: Text('Akun berhasil dibuat! Silakan masuk menggunakan email Anda.')),
                         );
                         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
                       } else {
                         // MEMANUSIAKAN: Memfilter error jika ada kendala server/validasi tanpa raw error text bray
                         String friendlyMessage = authProvider.errorMessage ?? 'Pendaftaran gagal. Silakan coba beberapa saat lagi.';
                         if (friendlyMessage.contains('taken')) {
                           friendlyMessage = 'Alamat email sudah terdaftar di sistem Ma\'had.';
                         }
                         
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(backgroundColor: Colors.red, content: Text(friendlyMessage)),
                         );
                       }
                     }
                  },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: authProvider.isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Daftar Akun', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Sudah memiliki akun? '),
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                },
                child: Text(
                  'Masuk di sini',
                  style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}