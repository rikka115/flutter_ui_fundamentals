// Kadek Rica Cahyani - 2415051026

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_keys.dart';
import 'config/supabase_config.dart';
import 'pages/login_page.dart';
import 'providers/course_controller.dart';
import 'providers/course_provider.dart';
import 'providers/profile_provider.dart';
import 'repositories/course_repository.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/responsive_shell.dart';
// ignore: unused_import
import 'services/course_api_service.dart';
import 'services/course_data_source.dart';
import 'services/course_service.dart';
import 'services/course_supabase_service.dart';
import 'services/notification_service.dart';

const String studentName = 'Kadek Rica Cahyani';
const String studentId = '2415051026';
const String studentNim = studentId;
const Color _royalBlue = Color(0xFF1D4ED8);
const Color _skyBlue = Color(0xFF3B82F6);
const Color _pageBackground = Color(0xFFF3F6FC);
const String baseUrl = 'https://course-api-pearl.vercel.app';
const String supabaseUrl = SupabaseConfig.url;
const String supabaseAnonKey = SupabaseConfig.anonKey;

String? supabaseInitializationError;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('Firebase belum dikonfigurasi: $e');
  }

  // Inisialisasi Supabase Client jika URL & Anon Key sudah diisi
  try {
    if (SupabaseConfig.isConfigured) {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
      );
    } else {
      supabaseInitializationError =
          'Konfigurasi Supabase belum diisi di lib/config/supabase_config.dart';
    }
  } catch (e) {
    supabaseInitializationError = e.toString();
    debugPrint('Supabase init warning: $e');
  }

  // ===========================================================================
  // KONFIGURASI DATA SOURCE AKTIF (Supabase & Local JSON Asset)
  // ===========================================================================
  final CourseDataSource dataSource = CourseSupabaseService();
  // final CourseDataSource dataSource = CourseApiService(baseUrl);
  final repository = CourseRepository(dataSource);

  // Tahap 10 & 12: Injeksi CourseService -> LocalCourseRepository -> CourseController
  final localCourseRepository = LocalCourseRepository(CourseService());

  runApp(
    // Kasus B: BuildContext yang memanggil Provider.of / context.watch / context.read
    // wajib berada di bawah MultiProvider (child subtree), bukan di atasnya,
    // agar tidak terjadi ProviderNotFoundException.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CourseProvider(repository)),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(
          create: (_) => CourseController(localCourseRepository),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Course Explorer v2',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _royalBlue,
          primary: _royalBlue,
          secondary: _skyBlue,
          surface: Colors.white,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        useMaterial3: true,
        scaffoldBackgroundColor: _pageBackground,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: AppBarTheme(
          backgroundColor: _pageBackground,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF1E3A8A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: const IconThemeData(color: _royalBlue),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFDBEAFE)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFF),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDBEAFE)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDBEAFE)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _royalBlue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDC2626)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _royalBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _royalBlue,
            side: const BorderSide(color: Color(0xFFBFDBFE)),
            minimumSize: const Size(0, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFDBEAFE),
          elevation: 8,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ),
        navigationRailTheme: NavigationRailThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFDBEAFE),
          selectedIconTheme: const IconThemeData(color: _royalBlue),
          unselectedIconTheme: const IconThemeData(color: Color(0xFF64748B)),
          selectedLabelTextStyle: GoogleFonts.plusJakartaSans(
            color: const Color(0xFF1E3A8A),
            fontWeight: FontWeight.w700,
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: _royalBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    if (supabaseInitializationError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Supabase gagal diinisialisasi:\n$supabaseInitializationError',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return StreamBuilder(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session =
            snapshot.data?.session ??
            Supabase.instance.client.auth.currentSession;

        if (session == null) return const LoginPage();
        return _AuthenticatedProject(key: ValueKey(session.user.id));
      },
    );
  }
}

class _AuthenticatedProject extends StatefulWidget {
  const _AuthenticatedProject({super.key});

  @override
  State<_AuthenticatedProject> createState() => _AuthenticatedProjectState();
}

class _AuthenticatedProjectState extends State<_AuthenticatedProject> {
  @override
  void initState() {
    super.initState();
    final courseProvider = context.read<CourseProvider>();
    final profileProvider = context.read<ProfileProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await courseProvider.loadCourses();
      await profileProvider.load();
      try {
        await NotificationService.instance.init();
        await NotificationService.instance.setupInteractedMessage();
      } catch (e) {
        debugPrint('Gagal mengaktifkan notifikasi: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const ResponsiveShell(
      homePage: HomeScreen(studentName: studentName, studentId: studentId),
      profilePage: ProfileScreen(
        studentName: studentName,
        studentId: studentId,
      ),
    );
  }
}
