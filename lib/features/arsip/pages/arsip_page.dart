import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/arsip_model.dart';
import '../services/arsip_service.dart';

class ArsipPage extends StatefulWidget {
  const ArsipPage({super.key});

  @override
  State<ArsipPage> createState() => _ArsipPageState();
}

class _ArsipPageState extends State<ArsipPage> {
  List<ArsipItem> _archives = [];
  bool _isLoading = true;
  String _selectedCategory = 'semua';
  final _searchController = TextEditingController();

  String _filterJenis = 'Semua';
  String _filterTahun = 'Semua';
  String _filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadArsip();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadArsip() async {
    setState(() => _isLoading = true);
    final list = await ArsipService.getArsipList();
    if (mounted) {
      setState(() {
        _archives = list;
        _isLoading = false;
      });
    }
  }

  List<ArsipItem> get _filteredArchives {
    return _archives.where((a) {
      final query = _searchController.text.trim().toLowerCase();
      final matchSearch =
          query.isEmpty ||
          a.judul.toLowerCase().contains(query) ||
          a.nomorDokumen.toLowerCase().contains(query);
      return matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: _loadArsip,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // TOP SEARCH
            Container(
              decoration: BoxDecoration(
                color: AppColors.inputBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Cari di sini...',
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
              'Arsip',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kelola dan temukan kembali dokumen yang telah diarsipkan.',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),

            // ACTION PILLS ROW (Semua Arsip, Arsip Surat Masuk, Arsip Surat Keluar)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryPill(
                    'Semua Arsip',
                    Icons.inventory_2,
                    isSelected: _selectedCategory == 'semua',
                    onTap: () => setState(() => _selectedCategory = 'semua'),
                  ),
                  const SizedBox(width: 8),
                  _buildCategoryPill(
                    'Arsip Surat Masuk',
                    Icons.mail_outline,
                    isSelected: _selectedCategory == 'masuk',
                    onTap: () => setState(() => _selectedCategory = 'masuk'),
                  ),
                  const SizedBox(width: 8),
                  _buildCategoryPill(
                    'Arsip Surat Keluar',
                    Icons.warning_amber_rounded,
                    isSelected: _selectedCategory == 'keluar',
                    onTap: () => setState(() => _selectedCategory = 'keluar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // FILTER CARD
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  // SEARCH INPUT
                  Container(
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: 12),
                      decoration: const InputDecoration(
                        hintText: 'Cari nama/nomor dokumen...',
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
                  const SizedBox(height: 10),

                  // ROW 1: JENIS DOKUMEN & TAHUN
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Jenis Dokumen',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _filterJenis,
                                  isExpanded: true,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textDark,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'Semua',
                                      child: Text('Semua'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Surat Masuk',
                                      child: Text('Surat Masuk'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Surat Keluar',
                                      child: Text('Surat Keluar'),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null)
                                      setState(() => _filterJenis = v);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tahun',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _filterTahun,
                                  isExpanded: true,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textDark,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'Semua',
                                      child: Text('Semua'),
                                    ),
                                    DropdownMenuItem(
                                      value: '2026',
                                      child: Text('2026'),
                                    ),
                                    DropdownMenuItem(
                                      value: '2025',
                                      child: Text('2025'),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null)
                                      setState(() => _filterTahun = v);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ROW 2: STATUS & RESET FILTER
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Status',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _filterStatus,
                                  isExpanded: true,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textDark,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'Semua',
                                      child: Text('Semua'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Diarsipkan',
                                      child: Text('Diarsipkan'),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null)
                                      setState(() => _filterStatus = v);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppColors.primaryBlue,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _filterJenis = 'Semua';
                                _filterTahun = 'Semua';
                                _filterStatus = 'Semua';
                              });
                            },
                            icon: const Icon(
                              Icons.refresh,
                              size: 14,
                              color: AppColors.primaryBlue,
                            ),
                            label: const Text(
                              'Reset Filter',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ARCHIVE CARDS
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                    color: AppColors.primaryBlue,
                  ),
                ),
              )
            else
              ..._filteredArchives.map((a) => _buildArchiveCard(a)),

            const SizedBox(height: 16),

            // NUMBERED PAGINATION FOOTER
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  const Text(
                    'Menampilkan 1–5 dari 52 data',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      const SizedBox(width: 6),
                      Container(
                        height: 32,
                        width: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Center(
                          child: Text(
                            '1',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        height: 32,
                        width: 32,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text(
                            '2',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        height: 32,
                        width: 32,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text(
                            '3',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '...',
                        style: TextStyle(color: AppColors.textGrey),
                      ),
                      const SizedBox(width: 6),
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
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryPill(
    String label,
    IconData icon, {
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.textGrey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArchiveCard(ArsipItem a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: AppColors.blueLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    a.indexNo,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.judul,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.subJudul,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  a.status,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // GREY INFO BOX (2x2 Grid)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _archiveField('Jenis Dokumen', a.jenisDokumen),
                    ),
                    Expanded(child: _archiveField('Tahun', a.tahun)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _archiveField('Nomor Dokumen', a.nomorDokumen),
                    ),
                    Expanded(child: Container()),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _archiveField('Tanggal Dokumen', a.tanggalDokumen),
                    ),
                    Expanded(
                      child: _archiveField('Diarsipkan Oleh', a.diarsipkanOleh),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // BOTTOM ROW
          Row(
            children: [
              const Icon(
                Icons.access_time,
                size: 13,
                color: AppColors.textGrey,
              ),
              const SizedBox(width: 4),
              Text(
                a.waktuArsip,
                style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.remove_red_eye_outlined,
                  size: 18,
                  color: AppColors.textGrey,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pratinjau arsip belum tersedia. Gunakan unduh berkas jika tersedia.')),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.more_vert,
                  size: 18,
                  color: AppColors.textGrey,
                ),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _archiveField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 9, color: AppColors.textGrey),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
