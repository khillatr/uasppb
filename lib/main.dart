import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth/login_page.dart';
import 'screens/student/home_page.dart';
import 'services/auth_service.dart';
import 'screens/admin/admin_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LokaKampusApp());
}

class LokaKampusApp extends StatelessWidget {
  const LokaKampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LokaKampus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

/// Belum login -> LoginPage.
/// Sudah login -> ambil role, lalu admin ke AdminHomePage, selain itu HomePage.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snapshot.data;
        if (user == null) return const LoginPage();
        return _RoleRouter(uid: user.uid);
      },
    );
  }
}

/// Mengambil role pengguna dari Firestore lalu memilih halaman tujuan.
class _RoleRouter extends StatefulWidget {
  final String uid;

  const _RoleRouter({required this.uid});

  @override
  State<_RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<_RoleRouter> {
  late Future<String> _role;

  @override
  void initState() {
    super.initState();
    _role = AuthService().getRole(widget.uid);
  }

  @override
  void didUpdateWidget(covariant _RoleRouter oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Akun berganti tanpa widget dibuat ulang: ambil role akun yang baru.
    if (oldWidget.uid != widget.uid) {
      _role = AuthService().getRole(widget.uid);
    }
  }

  void _retry() {
    setState(() => _role = AuthService().getRole(widget.uid));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _role,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Gagal memuat data akun.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                        onPressed: _retry, child: const Text('Coba lagi')),
                    const SizedBox(height: 8),
                    OutlinedButton(
                        onPressed: () => AuthService().logout(),
                        child: const Text('Keluar')),
                  ],
                ),
              ),
            ),
          );
        }
        // Hanya 'admin' yang masuk ke halaman admin; role lain dianggap mahasiswa.
        return snap.data == 'admin' ? const AdminHomePage() : const HomePage();
      },
    );
  }
}