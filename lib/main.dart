import 'dart:async';
import 'core/widgets/cinematic_splash.dart';
import 'features/notifikasi/services/notifikasi_service.dart';
import 'package:flutter/material.dart';
import 'core/storage/auth_storage.dart';
import 'features/auth/services/auth_service.dart';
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
  runApp(const EOfficeApp(initializeStorage: true));
}

class EOfficeApp extends StatefulWidget {
  final bool initializeStorage;
  final bool storageFailed;
  final bool validateOnStartup;
  const EOfficeApp({super.key, this.storageFailed = false,
    this.validateOnStartup = false, this.initializeStorage = false});

  @override
  State<EOfficeApp> createState() => _EOfficeAppState();
}

class _EOfficeAppState extends State<EOfficeApp> {
  bool _startupHold = false;
  bool _pending = false;
  bool _initializing = false;
  bool _storageFailed = false;
  bool _validationFailed = false;

  @override
  void initState() {
    super.initState();
    if (widget.initializeStorage) {
      _initializing = true;
      _startupHold = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        if (mounted) setState(() => _startupHold = false);
      });
      _initialize();
    } else if (widget.validateOnStartup && !widget.storageFailed) {
      _pending = true;
      _validate();
    }
  }

  Future<void> _initialize() async {
    try {
      await AuthStorage.init();
    } catch (_) {
      if (mounted) setState(() { _storageFailed = true; _initializing = false; });
      return;
    }
    if (!mounted) return;
    if (AuthStorage.isLoggedIn) await _validate();
    if (mounted) setState(() => _initializing = false);
  }

  Future<void> _validate() async {
    setState(() { _pending = true; _validationFailed = false; });
    try {
      await AuthService.validateRestoredSession();
    } catch (_) {
      if (mounted) setState(() => _validationFailed = true);
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: AuthStorage.authStateListenable,
    builder: (context, loggedIn, _) => _buildApp(loggedIn),
  );

  Widget _buildApp(bool loggedIn) {
    return MaterialApp(
      key: ValueKey<Object>(_startupHold || _initializing ? 'startup' : AuthStorage.generation),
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
      home: (widget.storageFailed || _storageFailed)
          ? const Scaffold(body: Center(child: Text('Penyimpanan sesi gagal. Mulai ulang aplikasi.')))
          : (_startupHold || _initializing || _pending)
              ? const CinematicSplash()
              : _validationFailed
                  ? Scaffold(body: Center(child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Sesi belum dapat diverifikasi.'),
                        TextButton(onPressed: _validate, child: const Text('Coba lagi')),
                      ],
                    )))
                  : loggedIn ? const MainScreen() : LoginPage(onLoginSuccess: () {}),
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
  Timer? _notificationTimer;
  bool _countLoading = false;

  final PageStorageBucket _bucket = PageStorageBucket();

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
    _notificationTimer = Timer.periodic(const Duration(seconds: 30), (_) => _loadUnreadCount());
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadUnreadCount() async {
    if (_countLoading) return;
    _countLoading = true;
    try {
      final count = await NotifikasiService.getUnreadCount();
      if (mounted) setState(() => _unreadNotifications = count);
    } catch (_) {
      // Preserve last confirmed count; retry on next refresh.
    } finally { _countLoading = false; }
  }

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _openNotifications() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => NotifikasiPage(
          showHeader: true,
          onModuleTap: (type) {
            Navigator.pop(context);
            _navigateToTab(type == 'tugas' ? 1 : type == 'dokumen' ? 2 : 3);
          },
          onSettingsTap: () => _openSettings(),
          onProfileTap: () { Navigator.pop(context); _navigateToTab(6); },
        ),
      ),
    );
    if (mounted) await _loadUnreadCount();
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
