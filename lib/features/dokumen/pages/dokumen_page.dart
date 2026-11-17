import 'detail_dokumen_page.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/dokumen_model.dart';
import '../services/dokumen_service.dart';

class DokumenPage extends StatefulWidget {
  final VoidCallback? onBuatDokumenTap;

  const DokumenPage({super.key, this.onBuatDokumenTap});

  @override
  State<DokumenPage> createState() => _DokumenPageState();
}

class _DokumenPageState extends State<DokumenPage> {
  List<DokumenItem> _documents = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilter = 'Semua';
  final _searchController = TextEditingController();

  final List<String> _filters = [
    'Semua',
    'Draft',
    'Terkirim',
    'Disetujui',
    'Ditolak',
  ];

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final docs = await DokumenService.getDokumenList();

      if (!mounted) return;

      setState(() {
        _documents = docs;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  List<DokumenItem> get _filteredDocs {
    return _documents.where((d) {
      final matchFilter =
          _selectedFilter == 'Semua' ||
          d.status.toLowerCase() == _selectedFilter.toLowerCase();
      final query = _searchController.text.trim().toLowerCase();
      final matchSearch =
          query.isEmpty ||
          d.judul.toLowerCase().contains(query) ||
          d.kode.toLowerCase().contains(query);
      return matchFilter && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: _loadDocuments,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // SEARCH BAR
            Container(
              decoration: BoxDecoration(
                color: AppColors.inputBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Cari dokumen, nomor surat...',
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
              'Dokumen Saya',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kelola arsip, draf, dan riwayat dokumen personal Anda.',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),

            // + BUAT DOKUMEN BUTTON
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
                onPressed:
                    widget.onBuatDokumenTap ??
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Membuka formulir pembuatan dokumen surat baru.',
                          ),
                        ),
                      );
                    },
                icon: const Icon(Icons.add, size: 20, color: Colors.white),
                label: const Text(
                  'Buat Dokumen',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // FILTER PILLS
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final f = _filters[idx];
                  final isSelected = _selectedFilter == f;

                  return ChoiceChip(
                    label: Text(f),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedFilter = f),
                    selectedColor: AppColors.blueLight,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.textDark,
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

            // DOCUMENT CARDS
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
              ...(_errorMessage == null ? _filteredDocs : <DokumenItem>[]).map(
                (doc) => _buildDocCard(doc),
              ),

            const SizedBox(height: 16),

            if (!_isLoading && _errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Gagal memuat dokumen.'),
                    const SizedBox(height: 8),
                    Text(_errorMessage!),
                    TextButton(
                      onPressed: _loadDocuments,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              )
            else if (!_isLoading && _filteredDocs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Tidak ada dokumen yang sesuai.'),
              ),

            if (!_isLoading && _errorMessage == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Menampilkan ${_filteredDocs.length} dari ${_documents.length} dokumen',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                ),
              ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  void _openDetail(DokumenItem doc) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => DetailDokumenPage(dokumen: doc)),
    );
  }

  Widget _buildDocCard(DokumenItem doc) {
    Color statusColor = AppColors.green;
    Color statusBg = AppColors.greenLight;
    IconData leadingIcon = Icons.description_outlined;
    Color iconBg = AppColors.blueLight;

    if (doc.status == 'Draft') {
      statusColor = AppColors.textGrey;
      statusBg = const Color(0xFFF1F5F9);
      leadingIcon = Icons.edit_note_outlined;
      iconBg = const Color(0xFFF1F5F9);
    } else if (doc.status == 'Terkirim') {
      statusColor = AppColors.primaryBlue;
      statusBg = AppColors.blueLight;
      leadingIcon = Icons.mail_outline;
      iconBg = AppColors.blueLight;
    } else if (doc.status == 'Ditolak') {
      statusColor = AppColors.red;
      statusBg = AppColors.redLight;
      leadingIcon = Icons.folder_open_outlined;
      iconBg = const Color(0xFFF1F5F9);
    }

    final isActionRed = doc.aksi.contains('Perbaiki');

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
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  leadingIcon,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.judul,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      doc.kode,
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
                  color: statusBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  doc.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: AppColors.textGrey,
              ),
              const SizedBox(width: 4),
              Text(
                doc.tanggal,
                style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
              ),
              const SizedBox(width: 10),
              Text(
                'ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ ${doc.kategori}',
                style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _openDetail(doc),
                child: Text(
                  'Detail',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isActionRed ? AppColors.red : AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
