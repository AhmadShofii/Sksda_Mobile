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
      final data = await DashboardService.load();
      if (!current()) return;
      setState(() {
        _tasks = data.tasks;
        _agenda = data.agenda;
        _summary = data.summary;
        _recentDisposisi = data.recent;
      });
    } catch (_) {
      if (current()) {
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          Wrap(spacing:8,children:[for(final patrol in [false,true]) OutlinedButton.icon(onPressed:()=>Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>ModulePage(patrol:patrol))),icon:Icon(patrol?Icons.assignment:Icons.calendar_month),label:Text(patrol?'Laporan Patroli':'Jadwal'))]),
          // SEARCH BAR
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
          const SizedBox(height: 16),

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

                if (_tasks.isEmpty)
                  const Text(
                    'Tidak ada tugas dengan deadline hari ini.',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                  )
                else
                  ..._tasks
                      .where(
                        (t) => ![
                          'selesai',
                          'completed',
                          'done',
                        ].contains(t.status.toLowerCase()),
                      )
                      .take(2)
                      .map((t) {
                        final urgent = t.prioritas.toUpperCase() == 'TINGGI';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildPriorityCard(
                            badgeText: t.prioritas.toUpperCase(),
                            badgeColor: urgent
                                ? AppColors.red
                                : AppColors.orange,
                            badgeBg: urgent
                                ? AppColors.redLight
                                : AppColors.orangeLight,
                            title: t.judul,
                            desc: t.deskripsi,
                            time: t.deadline ?? 'Tanpa deadline',
                            progress: (t.progress.clamp(0, 100)) / 100.0,
                            onKerjakan: () => widget.onTaskTap(t),
                          ),
                        );
                      }),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Agenda Pribadi Hari Ini', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_agenda.isEmpty) const Text('Tidak ada agenda pribadi hari ini.'),
                  ..._agenda.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(item),
                  )),
                ],
              ),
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
                    Text(
                      d.waktu,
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
