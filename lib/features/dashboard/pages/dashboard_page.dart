import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../tugas/models/tugas_model.dart';
import '../../../core/storage/auth_storage.dart';
import '../services/dashboard_service.dart';
import '../../m78/module_pages.dart';

class DashboardPage extends StatefulWidget {
  final Function(TugasItem) onTaskTap;
  final VoidCallback onAllTasksTap;
  final VoidCallback onDisposisiTap;

  const DashboardPage({
    super.key,
    required this.onTaskTap,
    required this.onAllTasksTap,
    required this.onDisposisiTap,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardSummary _summary = const DashboardSummary(
    tugasAktif: 0,
    deadlineHariIni: 0,
    disposisiBaru: 0,
    menungguReview: 0,
  );
  List<DashboardRecentDisposisi> _recentDisposisi = [];
  List<TugasItem> _tasks = [];
  List<String> _agenda = [];
  DashboardModuleStats _moduleStats = const DashboardModuleStats(suratMasuk: null, suratKeluar: null, arsip: null, laporanPatroli: null);
  bool _isLoading = true;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final request = ++_request;
    final generation = AuthStorage.generation;
    bool current() => mounted && request == _request && generation == AuthStorage.generation;
    setState(() { _isLoading = true; _failed = false; });

    try {
      final results = await Future.wait([
        DashboardService.load(),
        DashboardService.loadModuleStats(),
      ]);
      final data = results[0] as ({DashboardSummary summary, List<TugasItem> tasks, List<DashboardRecentDisposisi> recent, List<String> agenda});
      final moduleStats = results[1] as DashboardModuleStats;
      if (!current()) return;
      setState(() {
        _tasks = data.tasks;
        _agenda = data.agenda;
        _summary = data.summary;
        _recentDisposisi = data.recent;
        _moduleStats = moduleStats;
      });
    } catch (_) {
      if (current()) {
        if (!mounted) return;
        setState(() => _failed = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memuat dashboard. Periksa koneksi API.'),
          ),
        );
      }
    } finally {
      if (current()) setState(() => _isLoading = false);
    }
  }

  bool _isCompletedTask(TugasItem task) {
    final status = task.status.trim().toLowerCase();
    return const ['selesai', 'completed', 'done', 'dibatalkan', 'cancelled']
        .contains(status);
  }

  List<TugasItem> _priorityTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final candidates = _tasks.where((task) {
      if (_isCompletedTask(task)) return false;
      final deadline = task.deadline == null
          ? null
          : DateTime.tryParse(task.deadline!);
      final overdue = task.lewatDeadline ||
          (deadline != null &&
              DateTime(deadline.year, deadline.month, deadline.day)
                  .isBefore(today));
      final dueToday = deadline != null &&
          deadline.year == today.year &&
          deadline.month == today.month &&
          deadline.day == today.day;
      final highPriority = task.prioritas.trim().toUpperCase() == 'TINGGI';
      return overdue || dueToday || highPriority;
    }).toList();

    candidates.sort((a, b) {
      int rank(TugasItem task) {
        if (task.lewatDeadline) return 0;
        final deadline = task.deadline == null
            ? null
            : DateTime.tryParse(task.deadline!);
        if (deadline != null &&
            DateTime(deadline.year, deadline.month, deadline.day)
                .isBefore(today)) return 0;
        if (deadline != null &&
            deadline.year == today.year &&
            deadline.month == today.month &&
            deadline.day == today.day) return 1;
        if (task.prioritas.trim().toUpperCase() == 'TINGGI') return 2;
        return 3;
      }
      return rank(a).compareTo(rank(b));
    });
    return candidates.take(3).toList();
  }

  String _formatRecentTime(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month ${hour}:$minute';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_failed) return Center(child: TextButton(onPressed: _loadData, child: const Text('Gagal memuat dashboard. Coba lagi')));
    final recentDisposisi = _recentDisposisi;

    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Wrap(spacing:8,children:[for(final patrol in [false,true]) OutlinedButton.icon(onPressed:()=>Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>ModulePage(patrol:patrol))),icon:Icon(patrol?Icons.assignment:Icons.calendar_month),label:Text(patrol?'Laporan Patroli':'Jadwal'))]),
          // SEARCH BAR
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: 'Cari surat, disposisi, tugas...',
                hintStyle: TextStyle(fontSize: 12, color: AppColors.textGrey),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.textGrey,
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),

          // TITLE & SUBTITLE
          const Text(
            'Dashboard Saya',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola tugas, disposisi, dan pekerjaan Anda.',
            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 16),

          // 4 STAT CARDS (2x2 Grid)
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'TUGAS AKTIF',
                  count: '${_summary.tugasAktif}',
                  subtext: 'Tugas belum selesai',
                  icon: Icons.assignment_outlined,
                  iconColor: AppColors.primaryBlue,
                  iconBg: AppColors.blueLight,
                  subtextColor: AppColors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'DEADLINE HARI INI',
                  count: '${_summary.deadlineHariIni}',
                  subtext: '⚠️ Segera selesaikan',
                  icon: Icons.calendar_today_outlined,
                  iconColor: AppColors.orange,
                  iconBg: AppColors.orangeLight,
                  subtextColor: AppColors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'DISPOSISI BARU',
                  count: '${_summary.disposisiBaru}',
                  subtext: 'Menunggu tindak lanjut',
                  icon: Icons.mail_outline,
                  iconColor: const Color(0xFF6366F1),
                  iconBg: const Color(0xFFEEF2FF),
                  subtextColor: AppColors.textGrey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'MENUNGGU REVIEW',
                  count: '${_summary.menungguReview}',
                  subtext: 'Sedang diproses',
                  icon: Icons.description_outlined,
                  iconColor: AppColors.textGrey,
                  iconBg: const Color(0xFFF1F5F9),
                  subtextColor: AppColors.textGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ADDITIONAL MODULE COUNTS — sourced from Staff-authorized APIs.
          _buildSectionHeading('Ringkasan Dokumen', Icons.folder_open_outlined),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _buildCompactStatCard(
                      title: 'SURAT MASUK',
                      count: _moduleStats.suratMasuk,
                      icon: Icons.move_to_inbox_outlined,
                      color: AppColors.primaryBlue,
                      background: AppColors.blueLight,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _buildCompactStatCard(
                      title: 'SURAT KELUAR',
                      count: _moduleStats.suratKeluar,
                      icon: Icons.outbox_outlined,
                      color: AppColors.green,
                      background: AppColors.greenLight,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _buildCompactStatCard(
                      title: 'ARSIP',
                      count: _moduleStats.arsip,
                      icon: Icons.archive_outlined,
                      color: AppColors.orange,
                      background: AppColors.orangeLight,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _buildCompactStatCard(
                      title: 'LAPORAN PATROLI',
                      count: _moduleStats.laporanPatroli,
                      icon: Icons.travel_explore_outlined,
                      color: AppColors.treeGreen,
                      background: const Color(0xFFEAF5EA),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // PRIORITAS HARI INI SECTION
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.star, color: AppColors.red, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Prioritas Hari Ini',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: widget.onAllTasksTap,
                      child: const Text(
                        'Lihat Semua',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (_priorityTasks().isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_outline, size: 17, color: AppColors.green),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tidak ada tugas mendesak, terlambat, atau jatuh tempo hari ini.',
                            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ..._priorityTasks().map((t) {
                    final overdue = t.lewatDeadline ||
                        (t.deadline != null &&
                            DateTime.tryParse(t.deadline!) != null &&
                            DateTime(
                              DateTime.parse(t.deadline!).year,
                              DateTime.parse(t.deadline!).month,
                              DateTime.parse(t.deadline!).day,
                            ).isBefore(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)));
                    final urgent = overdue || t.prioritas.toUpperCase() == 'TINGGI';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildPriorityCard(
                        badgeText: overdue ? 'TERLAMBAT' : t.prioritas.toUpperCase(),
                        badgeColor: overdue ? AppColors.red : (urgent ? AppColors.red : AppColors.orange),
                        badgeBg: overdue ? AppColors.redLight : (urgent ? AppColors.redLight : AppColors.orangeLight),
                        title: t.judul,
                        desc: t.deskripsi,
                        time: overdue ? 'Melewati deadline • ${t.deadline ?? '-'}' : (t.deadline ?? 'Tanpa deadline'),
                        progress: (t.progress.clamp(0, 100)) / 100.0,
                        onKerjakan: () => widget.onTaskTap(t),
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7FC),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.event_note_outlined, size: 18, color: AppColors.primaryBlue),
                    SizedBox(width: 8),
                    Text(
                      'Agenda Hari Ini',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_agenda.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.event_busy_outlined, size: 18, color: AppColors.textGrey),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Belum ada agenda yang dijadwalkan untuk hari ini.',
                            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ..._agenda.map((item) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.schedule, size: 16, color: AppColors.primaryBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(fontSize: 12, color: AppColors.textDark, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  )),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // DISPOSISI TERBARU SECTION
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.mail_outline,
                      color: AppColors.primaryBlue,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Disposisi Terbaru',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.border),

                if (recentDisposisi.isEmpty)
                  const Text(
                    'Belum ada disposisi.',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                  )
                else
                  ...recentDisposisi.map((d) => _buildDisposisiRow(d)),

                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: widget.onDisposisiTap,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Lihat Kotak Masuk',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 11,
                          color: AppColors.primaryBlue,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryBlue),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactStatCard({
    required String title,
    required int? count,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080C3875),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 17),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            count?.toString() ?? '—',
            style: const TextStyle(
              fontSize: 27,
              height: 1.05,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            count == null ? 'Data belum tersedia' : 'Data aktual',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required String subtext,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color subtextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textGrey,
                  letterSpacing: 0.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtext,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: subtextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityCard({
    required String badgeText,
    required Color badgeColor,
    required Color badgeBg,
    required String title,
    required String desc,
    required String time,
    required double progress,
    required VoidCallback onKerjakan,
  }) {
    final pct = (progress * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: badgeColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textGrey,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time, size: 14, color: AppColors.red),
                  const SizedBox(width: 4),
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.red,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 32,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: onKerjakan,
                  child: const Text(
                    'Kerjakan',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'Progress',
                style: TextStyle(fontSize: 10, color: AppColors.textGrey),
              ),
              const Spacer(),
              Text(
                '$pct%',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                pct >= 70 ? AppColors.primaryBlue : AppColors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisposisiRow(DashboardRecentDisposisi d) {
    Color tagColor = AppColors.primaryBlue;
    Color tagBg = AppColors.blueLight;

    if (d.sifat == 'TINDAKAN') {
      tagColor = AppColors.red;
      tagBg = AppColors.redLight;
    } else if (d.sifat == 'BIASA') {
      tagColor = AppColors.textGrey;
      tagBg = const Color(0xFFF1F5F9);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.mail_outline,
              color: AppColors.textGrey,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        d.perihal,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatRecentTime(d.waktu),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  d.pengirim,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: tagBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    d.sifat,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: tagColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
