import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/disposisi_model.dart';
import '../services/disposisi_service.dart';
import 'detail_disposisi_page.dart';

class DisposisiPage extends StatefulWidget {
  const DisposisiPage({super.key});

  @override
  State<DisposisiPage> createState() => _DisposisiPageState();
}

class _DisposisiPageState extends State<DisposisiPage> {
  List<DisposisiItem> _items = [];
  bool _isLoading = true;
  bool _loadFailed = false;
  String _selectedStatus = 'Baru';
  final _searchController = TextEditingController();

  final List<String> _statusFilters = [
    'Baru',
    'Diterima',
    'Berjalan',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _loadDisposisi();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDisposisi() async {
    if (!mounted || (_isLoading && _loadFailed)) return;
    setState(() { _isLoading = true; _loadFailed = false; });
    try {
    final items = await DisposisiService.getDisposisiList();
    if (mounted) {
      setState(() {
        _items = items;
        _isLoading = false;
      });
    }
    } catch (_) {
      if (mounted) setState(() { _isLoading = false; _loadFailed = true; });
    }
  }

  void _openDetail(DisposisiItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailDisposisiPage(item: item)),
    ).then((_) => _loadDisposisi());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: _loadDisposisi,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // TITLE & SUBTITLE
            const Text(
              'Disposisi Saya',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kelola dan tindaklanjuti instruksi resmi yang ditugaskan kepada Anda.',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),

            // + LAPOR TINDAK LANJUT BUTTON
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
                  if (_items.isNotEmpty) {
                    _openDetail(_items.first);
                  }
                },
                icon: const Icon(Icons.add, size: 20, color: Colors.white),
                label: const Text(
                  'Lapor Tindak Lanjut',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // FILTER TABS (Baru 3, Diterima, Berjalan, Selesai)
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _statusFilters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final status = _statusFilters[idx];
                  final isSelected = _selectedStatus == status;
                  final count = status == 'Baru' ? '3' : '';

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
                    onSelected: (_) => setState(() => _selectedStatus = status),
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
            const SizedBox(height: 14),

            // FILTER ROW (Semua Prioritas, Cari no. disposisi...)
            Row(
              children: [
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: 'Semua Prioritas',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textDark,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Semua Prioritas',
                          child: Text('Semua Prioritas'),
                        ),
                        DropdownMenuItem(
                          value: 'Segera',
                          child: Text('Segera'),
                        ),
                        DropdownMenuItem(
                          value: 'Penting',
                          child: Text('Penting'),
                        ),
                      ],
                      onChanged: (_) {},
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'Cari no. disposisi...',
                        hintStyle: TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: 18,
                          color: AppColors.textGrey,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // DISPOSISI CARDS
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                    color: AppColors.primaryBlue,
                  ),
                ),
              )
            else if (_loadFailed)
              TextButton(onPressed: _loadDisposisi, child: const Text('Gagal memuat disposisi. Coba lagi'))
            else if (_items.isEmpty)
              const Center(child: Text('Tidak ada disposisi'))
            else
              ..._items.map((item) => _buildDisposisiCard(item)),

            const SizedBox(height: 16),

            // PAGINATION FOOTER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${_loadFailed ? 0 : _items.length} disposisi',
                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
                Row(
                  children: [
                    Container(
                      height: 32,
                      width: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        size: 18,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      height: 32,
                      width: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _buildDisposisiCard(DisposisiItem item) {
    final isSegera = item.sifat == 'SEGERA';
    final badgeColor = isSegera ? AppColors.red : AppColors.orange;
    final badgeBg = isSegera ? AppColors.redLight : AppColors.orangeLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CARD HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    size: 16,
                    color: AppColors.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.nomorDisposisi,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 6, color: badgeColor),
                    const SizedBox(width: 4),
                    Text(
                      item.sifat,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // DEADLINE WARNING BOX
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSegera
                  ? AppColors.redLight.withValues(alpha: 0.5)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  isSegera ? Icons.access_time : Icons.calendar_today_outlined,
                  size: 13,
                  color: isSegera ? AppColors.red : AppColors.textDark,
                ),
                const SizedBox(width: 6),
                Text(
                  'Batas Waktu:',
                  style: TextStyle(
                    fontSize: 10,
                    color: isSegera ? AppColors.red : AppColors.textGrey,
                  ),
                ),
                const Spacer(),
                Text(
                  '${item.batasWaktu}, ${item.batasWaktuJam}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSegera ? AppColors.red : AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // INFO SURAT ASAL
          const Text(
            'INFO SURAT ASAL',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.nomorSuratAsal,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.perihal,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 10),

          // QUOTE INSTRUKSI PIMPINAN
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 12,
                      color: AppColors.textGrey,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'INSTRUKSI PIMPINAN:',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '"${item.instruksi}"',
                  style: const TextStyle(
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // TINDAK LANJUT BUTTON
          Container(
            width: double.infinity,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.blueLight.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _openDetail(item),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Tindak Lanjuti Disposisi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: AppColors.primaryBlue,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
