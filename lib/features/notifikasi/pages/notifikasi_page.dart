import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../models/notifikasi_model.dart';
import '../services/notifikasi_service.dart';
import '../../pengaturan/pages/pengaturan_page.dart';

class NotifikasiPage extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onBackTap;
  final bool showHeader;
  final ValueChanged<String>? onModuleTap;

  const NotifikasiPage({
    super.key,
    this.onNotificationTap,
    this.onSettingsTap,
    this.onProfileTap,
    this.onBackTap,
    this.showHeader = true,
    this.onModuleTap,
  });

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  List<NotifikasiItem> _items = [];
  bool _isLoading = true;
  bool _failed = false;
  bool _busy = false;
  int _request = 0;
  int _serverUnread = 0;
  String _selectedFilter = 'Semua';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _filters = [
    'Semua',
    'Belum Dibaca',
    'Surat',
    'Tugas',
    'Sistem',
  ];

  @override
  void initState() {
    super.initState();
    _loadNotifikasi();
    _loadFilterPreference();
  }

  Future<void> _loadFilterPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted && _selectedFilter == 'Semua' && (prefs.getBool('notification_unread_only') ?? false)) setState(() => _selectedFilter = 'Belum Dibaca');
    } catch (_) { /* Default filter remains available. */ }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifikasi() async {
    final request = ++_request;
    setState(() { _isLoading = true; _failed = false; });
    try {
      final list = await NotifikasiService.getNotifikasiList();
      final count = await NotifikasiService.getUnreadCount();
      if (!mounted || request != _request) return;
      setState(() { _items = list; _serverUnread = count; _isLoading = false; });
    } catch (_) {
      if (mounted && request == _request) setState(() { _items = []; _serverUnread = 0; _failed = true; _isLoading = false; });
    }
  }

  Future<void> _markAllAsRead() async {
    if (_busy || _isLoading || _failed) return;
    setState(() => _busy = true);
    try {
      await NotifikasiService.markAllAsRead();
      if (mounted) await _loadNotifikasi();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memperbarui status baca.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<NotifikasiItem> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();
    return _items.where((item) {
      // Filter by chip
      if (_selectedFilter == 'Belum Dibaca' && item.isRead) return false;
      if (_selectedFilter == 'Surat' && item.tipe != 'surat') return false;
      if (_selectedFilter == 'Tugas' && item.tipe != 'tugas') return false;
      if (_selectedFilter == 'Sistem' &&
          item.tipe != 'sistem' &&
          item.tipe != 'dokumen')
        return false;

      // Filter by search
      if (query.isNotEmpty) {
        final matchJudul = item.judul.toLowerCase().contains(query);
        final matchPesan = item.pesan.toLowerCase().contains(query);
        return matchJudul || matchPesan;
      }
      return true;
    }).toList();
  }

  int get _unreadCount => _serverUnread;
  int get _suratCount => _items.where((i) => i.tipe == 'surat').length;
  int get _tugasCount => _items.where((i) => i.tipe == 'tugas').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (widget.showHeader)
              AppHeader(
                unreadNotifications: _unreadCount,
                onNotificationTap: widget.onNotificationTap,
                onSettingsTap:
                    widget.onSettingsTap ??
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PengaturanPage(),
                        ),
                      );
                    },
                onProfileTap: widget.onProfileTap,
              ),
            // Search Bar below Header (matches original design)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.textGrey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() {}),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textDark,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Cari di sini...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: AppColors.textGrey,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadNotifikasi,
                color: AppColors.primaryBlue,
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  children: [
                    // Back button if popped as standalone page
                    if (Navigator.canPop(context))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(8),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.arrow_back,
                                    size: 20,
                                    color: AppColors.textDark,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Kembali',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Title & subtitle
                    const Text(
                      'Notifikasi',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pantau informasi dan aktivitas terbaru pada sistem.',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 16),

                    // Filter chips row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _filters.map((f) {
                          final isSelected = _selectedFilter == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () => setState(() => _selectedFilter = f),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryBlue
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryBlue
                                        : AppColors.cardBorder,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  f,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textDark,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // "Tandai semua dibaca" link right-aligned
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: _markAllAsRead,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Tandai semua dibaca',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3 Stat Cards (Belum Dibaca, Surat, Tugas)
                    Row(
                      children: [
                        // Card 1: Belum Dibaca (light blue background)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F6FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFD0E2FF),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Belum Dibaca',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryBlue,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '$_unreadCount',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Card 2: Surat (white card)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Surat',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Icon(
                                      Icons.description_outlined,
                                      size: 16,
                                      color: AppColors.textGrey,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '$_suratCount',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Card 3: Tugas (white card)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Tugas',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Icon(
                                      Icons.check,
                                      size: 16,
                                      color: AppColors.textGrey,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '$_tugasCount',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Section Title: NOTIFIKASI TERBARU
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'NOTIFIKASI TERBARU',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          '$_unreadCount belum dibaca',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // List of notifications inside rounded card
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      )
                    else if (_failed)
                      Center(child: TextButton(onPressed: _loadNotifikasi, child: const Text('Gagal memuat notifikasi. Coba lagi')))
                    else if (_filteredItems.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Center(
                          child: Text(
                            'Tidak ada notifikasi',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _filteredItems.length,
                          separatorBuilder: (context, index) => const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.cardBorder,
                          ),
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            return _buildNotificationItem(item);
                          },
                        ),
                      ),
                    const SizedBox(height: 20),

                    // Preferensi Notifikasi Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Preferensi Notifikasi',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Atur jenis pemberitahuan yang ingin diterima.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(height: 14),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PengaturanPage(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Pengaturan Notifikasi',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 18,
                                    color: AppColors.textGrey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(NotifikasiItem item) {
    Color bgIcon = const Color(0xFFEBF3FF);
    Color borderColor = const Color(0xFFD0E2FF);
    IconData icon = Icons.add;
    Color iconColor = AppColors.primaryBlue;
    Color rowBg = Colors.white;

    if (item.tipe == 'tugas') {
      bgIcon = const Color(0xFFFFF4E5);
      borderColor = const Color(0xFFFFE0B2);
      icon = Icons.add;
      iconColor = const Color(0xFFFF9800);
      if (!item.isRead) rowBg = const Color(0xFFFFFBF5);
    } else if (item.tipe == 'dokumen') {
      bgIcon = const Color(0xFFE8F8F0);
      borderColor = const Color(0xFFC8E6C9);
      icon = Icons.check;
      iconColor = const Color(0xFF10B981);
      if (!item.isRead) rowBg = const Color(0xFFF4FDF8);
    } else if (item.tipe == 'surat') {
      if (item.judul.toLowerCase().contains('disetujui')) {
        bgIcon = const Color(0xFFF1F5F9);
        borderColor = const Color(0xFFE2E8F0);
        icon = Icons.remove;
        iconColor = const Color(0xFF71829D);
      } else {
        bgIcon = const Color(0xFFEBF3FF);
        borderColor = const Color(0xFFD0E2FF);
        icon = Icons.add;
        iconColor = AppColors.primaryBlue;
      }
    }

    return InkWell(
      onTap: () async {
        if (_busy || _isLoading) return;
        setState(() => _busy = true);
        try {
          if (!item.isRead) {
            await NotifikasiService.markAsRead(item.id);
            if (!mounted) return;
            await _loadNotifikasi();
          }
          if (!mounted) return;
          final open = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
            title: Text(item.judul), content: SingleChildScrollView(child: Text(item.pesan)),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Tutup')),
              if (widget.onModuleTap != null && ['surat', 'tugas', 'dokumen'].contains(item.tipe))
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Buka modul'))],
          ));
          if (mounted && open == true) widget.onModuleTap?.call(item.tipe);
        } catch (_) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memperbarui notifikasi.')));
        } finally {
          if (mounted) setState(() => _busy = false);
        }
      },
      child: Container(
        color: rowBg,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: bgIcon,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.judul,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.pesan,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.waktu,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            if (!item.isRead)
              Container(
                margin: const EdgeInsets.only(top: 4, left: 8),
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
