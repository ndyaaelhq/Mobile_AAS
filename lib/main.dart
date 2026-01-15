import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'constants.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🚀 Starting Notes App...');
  print('📡 Supabase URL: ${AppConstants.supabaseUrl}');
  
  try {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
    print('✅ Supabase initialized successfully!');
  } catch (e) {
    print('❌ Supabase initialization failed: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AuthWrapper(),  // ← Hanya ini yang menentukan halaman awal
      debugShowCheckedModeBanner: false,
      routes: {
        // '/': (context) => const AuthWrapper(),  // ← DIHAPUS (konflik dengan home)
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    
    // Listen untuk perubahan auth state
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      print('🎯 Auth State Changed: ${data.event}');
      print('👤 User Email: ${data.session?.user.email}');
      print('🔑 Has Session: ${data.session != null}');
      
      if (mounted) {
        setState(() {});
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final currentUser = Supabase.instance.client.auth.currentUser;
    final currentSession = Supabase.instance.client.auth.currentSession;
    
    print('=== AUTH WRAPPER ===');
    print('👤 User: ${currentUser?.email}');
    print('🔐 Session: ${currentSession != null}');
    print('===================');
    
    // User sudah login
    if (currentSession != null) {
      print('✅ User authenticated, showing HomeScreen');
      return const HomeScreen();
    }
    
    // User belum login
    print('❌ No session, showing LoginScreen');
    return const LoginScreen();
  }
}