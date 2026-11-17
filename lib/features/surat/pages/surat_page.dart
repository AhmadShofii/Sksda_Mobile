import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/surat_model.dart';
import '../services/surat_service.dart';
import 'buat_surat_page.dart';
import 'preview_surat_page.dart';

class SuratPage extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const SuratPage({super.key, this.onNavigateTab});

  @override
  State<SuratPage> createState() => _SuratPageState();
}

class _SuratPageState extends State<SuratPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<SuratItem> _suratMasukList = [];
  List<SuratItem> _suratKeluarList = [];
  bool _isLoading = true;

  final _searchController = TextEditingController();
  String _selectedSifat = 'Semua Sifat';
  String _selectedStatus = 'Semua Status';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadSurat();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSurat() async {
    setState(() => _isLoading = true);
    final masuk = await SuratService.getSuratMasuk();
    final keluar = await SuratService.getSuratKeluar();
    if (mounted) {
      setState(() {
        _suratMasukList = masuk;
        _suratKeluarList = keluar;
        _isLoading = false;
      });
    }
  }

  void _openBuatSurat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuatSuratPage(onSuccess: () => _loadSurat()),
      ),
    );
  }

  void _openPreview(SuratItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PreviewSuratPage(surat: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: _loadSurat,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // TITLE & SUBTITLE
            const Text(
              'Surat',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kelola semua korespondensi resmi BKSDA Jawa Tengah.',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),

            // + BUAT SURAT KELUAR BUTTON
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
                onPressed: _openBuatSurat,
                icon: const Icon(Icons.add, size: 20, color: Colors.white),
                label: const Text(
                  'Buat Surat Keluar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // TAB BAR (Surat Masuk, Surat Keluar, Draft, Arsip)
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primaryBlue,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primaryBlue,
              indicatorWeight: 3,
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              tabs: const [
                Tab(text: 'Surat Masuk'),
                Tab(text: 'Surat Keluar'),
                Tab(text: 'Draft'),
                Tab(text: 'Arsip'),
              ],
            ),
            const SizedBox(height: 16),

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
                  hintText: 'Cari surat, disposisi, atau dokumen...',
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
            const SizedBox(height: 10),

            // FILTER ROW (Semua Sifat, Semua Status, mm/dd/yyyy)
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedSifat,
                        isExpanded: true,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textDark,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Semua Sifat',
                            child: Text('Semua Sifat'),
                          ),
                          DropdownMenuItem(
                            value: 'Penting',
                            child: Text('Penting'),
                          ),
                          DropdownMenuItem(
                            value: 'Biasa',
                            child: Text('Biasa'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedSifat = val);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedStatus,
                        isExpanded: true,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textDark,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Semua Status',
                            child: Text('Semua Status'),
                          ),
                          DropdownMenuItem(
                            value: 'Diterima',
                            child: Text('Diterima'),
                          ),
                          DropdownMenuItem(
                            value: 'Diproses',
                            child: Text('Diproses'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedStatus = val);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'mm/dd/yyyy',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // SURAT ITEMS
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
              ..._suratMasukList.map((s) => _buildSuratCard(s)),

            const SizedBox(height: 16),

            // PAGINATION FOOTER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Menampilkan 1-3 dari 45 surat',
                  style: TextStyle(fontSize: 11, color: AppColors.textGrey),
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

  Widget _buildSuratCard(SuratItem surat) {
    Color tagColor = AppColors.primaryBlue;
    Color tagBg = AppColors.blueLight;

    if (surat.status == 'Penting') {
      tagColor = AppColors.red;
      tagBg = AppColors.redLight;
    } else if (surat.status == 'Biasa') {
      tagColor = AppColors.textGrey;
      tagBg = const Color(0xFFF1F5F9);
    }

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tagBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (surat.status == 'Penting') ...[
                      const Icon(Icons.circle, size: 6, color: AppColors.red),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      surat.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: tagColor,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _openPreview(surat),
                child: const Row(
                  children: [
                    Icon(
                      Icons.remove_red_eye_outlined,
                      size: 13,
                      color: AppColors.textGrey,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Detail',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            surat.nomor,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),

          Row(
            children: [
              const Icon(
                Icons.apartment_outlined,
                size: 13,
                color: AppColors.textGrey,
              ),
              const SizedBox(width: 4),
              Text(
                surat.pihak,
                style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            surat.perihal,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),

          if (surat.isi != null && surat.isi!.isNotEmpty)
            Text(
              surat.isi!,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 12,
                    color: AppColors.textGrey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    surat.tanggal,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  if (widget.onNavigateTab != null) {
                    widget.onNavigateTab!(4); // Disposisi tab
                  }
                },
                child: Text(
                  surat.status == 'Penting'
                      ? 'Lihat Lembar Disposisi →'
                      : (surat.status == 'Didisposisikan'
                            ? '• Menunggu Tindak Lanjut'
                            : 'Arsip Masuk'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: surat.status == 'Didisposisikan'
                        ? AppColors.orange
                        : AppColors.primaryBlue,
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
