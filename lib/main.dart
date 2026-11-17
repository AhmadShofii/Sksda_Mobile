import 'package:flutter/material.dart';
import 'core/storage/auth_storage.dart';
import 'core/theme/app_colors.dart';
import 'core/widgets/app_bottom_bar.dart';
import 'core/widgets/app_header.dart';
import 'features/auth/pages/login_page.dart';
import 'features/dashboard/pages/dashboard_page.dart';
import 'features/tugas/pages/tugas_page.dart';
import 'features/tugas/pages/detail_tugas_page.dart';
// import 'features/tugas/models/tugas_model.dart';
import 'features/dokumen/pages/dokumen_page.dart';
import 'features/surat/pages/surat_page.dart';
import 'features/disposisi/pages/disposisi_page.dart';
import 'features/arsip/pages/arsip_page.dart';
import 'features/profil/pages/profil_page.dart';
import 'features/notifikasi/pages/notifikasi_page.dart';
import 'features/pengaturan/pages/pengaturan_page.dart';

// =====================================================
// E-OFFICE BKSDA JAWA TENGAH — SKSDA WILAYAH II PEMALANG
// APLIKASI MOBILE STAF
// Version 1.0.0
// =====================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthStorage.init();
  runApp(const EOfficeApp());
}

class EOfficeApp extends StatelessWidget {
  const EOfficeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Office SKSDA II Pemalang',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryBlue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textDark,
          surfaceTintColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.cardBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1.5,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
      home: const AuthGateway(),
    );
  }
}

// =====================================================
// AUTH GATEWAY — Listens to authStateListenable
// Routes to LoginPage or MainScreen based on auth state
// =====================================================

class AuthGateway extends StatelessWidget {
  const AuthGateway({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AuthStorage.authStateListenable,
      builder: (context, isLoggedIn, _) {
        if (isLoggedIn) {
          return const MainScreen();
        }
        return LoginPage(
          onLoginSuccess: () {
            // authStateListenable will trigger rebuild automatically
          },
        );
      },
    );
  }
}

// =====================================================
// MAIN SCREEN — 7-Tab Bottom Navigation
// Tabs: Beranda(0) Tugas(1) Dokumen(2) Surat(3)
//       Disposisi(4) Arsip(5) Profil(6)
// =====================================================

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _unreadNotifications = 0;

  final PageStorageBucket _bucket = PageStorageBucket();

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    // Will load from NotifikasiService on first open
    // Using 0 default; header badge refreshes when notification tab visited
    setState(() => _unreadNotifications = 0);
  }

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openNotifications() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => NotifikasiPage(
          showHeader: true,
          onSettingsTap: () => _openSettings(),
          onProfileTap: () => _navigateToTab(6),
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => PengaturanPage(
          showHeader: true,
          onNotificationTap: _openNotifications,
          onProfileTap: () => _navigateToTab(6),
        ),
      ),
    );
  }

  // ------------------------------------------------
  // HEADER (shown on most tabs)
  // ------------------------------------------------
  PreferredSizeWidget _buildHeader() {
    return AppHeader(
      unreadNotifications: _unreadNotifications,
      onNotificationTap: _openNotifications,
      onSettingsTap: _openSettings,
      onProfileTap: () => _navigateToTab(6),
    );
  }

  // ------------------------------------------------
  // TAB BODY
  // ------------------------------------------------
  Widget _buildBody() {
    switch (_currentIndex) {
      case 0: // Beranda / Dashboard
        return Scaffold(
          appBar: _buildHeader(),
          backgroundColor: AppColors.background,
          body: DashboardPage(
            onTaskTap: (task) {
              Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => DetailTugasPage(task: task)),
              );
            },
            onAllTasksTap: () => _navigateToTab(1),
            onDisposisiTap: () => _navigateToTab(4),
          ),
        );

      case 1: // Tugas Saya
        return Scaffold(
          appBar: _buildHeader(),
          backgroundColor: AppColors.background,
          body: TugasPage(
            onTaskTap: (task) {
              Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => DetailTugasPage(task: task)),
              );
            },
          ),
        );

      case 2: // Dokumen
        return Scaffold(
          appBar: _buildHeader(),
          backgroundColor: AppColors.background,
          body: DokumenPage(onBuatDokumenTap: () => _navigateToTab(3)),
        );

      case 3: // Surat
        return Scaffold(
          appBar: _buildHeader(),
          backgroundColor: AppColors.background,
          body: SuratPage(onNavigateTab: _navigateToTab),
        );

      case 4: // Disposisi
        return Scaffold(
          appBar: _buildHeader(),
          backgroundColor: AppColors.background,
          body: const DisposisiPage(),
        );

      case 5: // Arsip
        return Scaffold(
          appBar: _buildHeader(),
          backgroundColor: AppColors.background,
          body: const ArsipPage(),
        );

      case 6: // Profil
        return Scaffold(
          appBar: _buildHeader(),
          backgroundColor: AppColors.background,
          body: ProfilPage(
            onLogout:
                null, // authStateListenable handles redirect automatically
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageStorage(bucket: _bucket, child: _buildBody()),
      bottomNavigationBar: AppBottomBar(
        currentIndex: _currentIndex,
        onTap: _navigateToTab,
      ),
    );
  }
}
