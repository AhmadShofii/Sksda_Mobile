import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/tugas_model.dart';
import '../services/tugas_service.dart';

class TugasPage extends StatefulWidget {
  final Function(TugasItem) onTaskTap;

  const TugasPage({super.key, required this.onTaskTap});

  @override
  State<TugasPage> createState() => _TugasPageState();
}

class _TugasPageState extends State<TugasPage> {
  List<TugasItem> _tasks = [];
  bool _isLoading = true;
  String _selectedStatus = 'Semua';
  final _searchController = TextEditingController();

  final List<String> _statusFilters = [
    'Semua',
    'Belum Mulai',
    'Berjalan',
    'Menunggu Review',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final tasks = await TugasService.getTugasList();

      if (!mounted) return;

      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat tugas: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<TugasItem> get _filteredTasks {
    return _tasks.where((t) {
      final matchStatus =
          _selectedStatus == 'Semua' ||
          t.status.toLowerCase() == _selectedStatus.toLowerCase();
      final query = _searchController.text.trim().toLowerCase();
      final matchSearch =
          query.isEmpty ||
          t.judul.toLowerCase().contains(query) ||
          t.deskripsi.toLowerCase().contains(query);
      return matchStatus && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: _loadTasks,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // TITLE & SUBTITLE
          const Text(
            'Tugas Saya',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kelola dan pantau seluruh tugas dan disposisi yang diberikan kepada Anda.',
            style: TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 16),

          // LARGE + TUGAS BARU BUTTON
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Penerbitan tugas baru adalah kewenangan Kepala Seksi. Staf dapat memperbarui tugas yang ditugaskan.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add, size: 20, color: Colors.white),
              label: const Text(
                'Tugas Baru',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // SEARCH INPUT & FILTER BUTTON
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Cari tugas...',
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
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
              ),
              const SizedBox(width: 8),
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.tune,
                    color: AppColors.textDark,
                    size: 20,
                  ),
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // FILTER PILLS
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _statusFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final status = _statusFilters[idx];
                final isSelected = _selectedStatus == status;
                final count = status == 'Semua' ? '${_tasks.length}' : '';

                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(status),
                      if (count.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : AppColors.primaryBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            count,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? AppColors.primaryBlue
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedStatus = status);
                  },
                  selectedColor: AppColors.primaryBlue,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.primaryBlue
                        : AppColors.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // TASK LIST
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: AppColors.primaryBlue),
              ),
            )
          else if (_filteredTasks.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: const Text(
                'Tidak ada tugas yang sesuai.',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13),
              ),
            )
          else
            ..._filteredTasks.map((t) => _buildTaskCard(t)),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTaskCard(TugasItem task) {
    Color priorityColor = AppColors.orange;
    Color priorityBg = AppColors.orangeLight;

    if (task.prioritas.toUpperCase().contains('HIGH') ||
        task.prioritas.toUpperCase().contains('TINGGI')) {
      priorityColor = AppColors.red;
      priorityBg = AppColors.redLight;
    } else if (task.prioritas.toUpperCase().contains('LOW') ||
        task.prioritas.toUpperCase().contains('RENDAH')) {
      priorityColor = AppColors.textGrey;
      priorityBg = const Color(0xFFF1F5F9);
    }

    Color statusColor = AppColors.primaryBlue;
    Color statusBg = AppColors.blueLight;

    if (task.status == 'Belum Mulai') {
      statusColor = AppColors.textGrey;
      statusBg = const Color(0xFFF1F5F9);
    } else if (task.status == 'Menunggu Review') {
      statusColor = AppColors.orange;
      statusBg = AppColors.orangeLight;
    } else if (task.status == 'Selesai') {
      statusColor = AppColors.green;
      statusBg = AppColors.greenLight;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => widget.onTaskTap(task),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    task.judul,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: priorityBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    task.prioritas,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: priorityColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              task.deskripsi,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textGrey,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.blueLight,
                  child: Text(
                    task.avatar,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  task.pemberiNama,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: AppColors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  task.deadline ?? 'Besok',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                const Text(
                  'Progress',
                  style: TextStyle(fontSize: 10, color: AppColors.textGrey),
                ),
                const Spacer(),
                Text(
                  '${task.progress}%',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    task.status,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: task.progress / 100.0,
                minHeight: 5,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(
                  task.progress == 100
                      ? AppColors.green
                      : (task.progress >= 50
                            ? AppColors.primaryBlue
                            : AppColors.orange),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
