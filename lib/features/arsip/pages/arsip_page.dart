import 'package:flutter/material.dart';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../m78/module_pages.dart';

class ArsipPage extends StatefulWidget {
  const ArsipPage({super.key});

  @override
  State<ArsipPage> createState() => _ArsipPageState();
}

class _ArsipPageState extends State<ArsipPage> {
  final _searchController = TextEditingController();
  final _categoryController = TextEditingController();
  final _yearController = TextEditingController();

  String _jenis = '';
  int _page = 1;
  int _lastPage = 1;
  int _total = 0;
  bool _busy = true;
  bool _failed = false;
  List<Map<String, dynamic>> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _categoryController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _load({bool resetPage = false}) async {
    if (resetPage) _page = 1;
    setState(() {
      _busy = true;
      _failed = false;
    });

    try {
      final response = await ApiClient.get(
        ApiConfig.arsip,
        queryParams: {
          'search': _searchController.text.trim(),
          'kategori': _categoryController.text.trim(),
          'tahun': _yearController.text.trim(),
          'jenis': _jenis,
          'page': '$_page',
          'per_page': '20',
        },
      );

      if (response is! Map || response['data'] is! List) {
        throw const FormatException('Format data arsip tidak valid.');
      }

      final pagination = response['pagination'] is Map
          ? Map<String, dynamic>.from(response['pagination'] as Map)
          : <String, dynamic>{};
      final rows = (response['data'] as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .toList();

      if (!mounted) return;
      setState(() {
        _rows = rows;
        _page = int.tryParse('${pagination['current_page'] ?? _page}') ?? _page;
        final parsedLastPage =
            int.tryParse('${pagination['last_page'] ?? 1}') ?? 1;
        _lastPage = parsedLastPage < 1 ? 1 : parsedLastPage;
        _total = int.tryParse('${pagination['total'] ?? rows.length}') ??
            rows.length;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _value(Map<String, dynamic> row, String key) =>
      row[key]?.toString().trim() ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: () => _load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          children: [
            _buildHero(),
            const SizedBox(height: 20),
            _buildSearch(),
            const SizedBox(height: 16),
            _buildFilters(),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Daftar Arsip',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!_busy && !_failed)
                  Text(
                    '$_total dokumen',
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_busy)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 44),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_failed)
              _buildMessage(
                icon: Icons.cloud_off_outlined,
                title: 'Arsip belum dapat dimuat',
                subtitle: 'Periksa koneksi, lalu coba muat ulang.',
                action: 'Coba lagi',
                onPressed: () => _load(),
              )
            else if (_rows.isEmpty)
              _buildMessage(
                icon: Icons.folder_open_outlined,
                title: 'Belum ada arsip',
                subtitle: 'Ubah kata kunci atau filter pencarian.',
              )
            else ...[
              for (final row in _rows) _buildArchiveCard(row),
              const SizedBox(height: 8),
              _buildPagination(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF174A8B), Color(0xFF0B2D59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: .16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.archive_outlined, color: Colors.white, size: 25),
              SizedBox(width: 10),
              Text(
                'ARSIP DOKUMEN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          SizedBox(height: 14),
          Text(
            'Dokumen tersimpan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Temukan dan buka kembali dokumen kedinasan yang dapat Anda akses.',
            style: TextStyle(color: Color(0xFFDCE8F8), height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _load(resetPage: true),
      decoration: InputDecoration(
        hintText: 'Cari nomor surat atau perihal',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: IconButton(
          tooltip: 'Cari',
          onPressed: _busy ? null : () => _load(resetPage: true),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded,
                  color: AppColors.primaryBlue, size: 18),
              SizedBox(width: 8),
              Text(
                'Filter arsip',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _jenis,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Jenis dokumen',
              prefixIcon: Icon(Icons.category_outlined),
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: '', child: Text('Semua jenis')),
              DropdownMenuItem(
                  value: 'surat_masuk', child: Text('Surat masuk')),
              DropdownMenuItem(
                  value: 'surat_keluar', child: Text('Surat keluar')),
            ],
            onChanged: _busy
                ? null
                : (value) => setState(() => _jenis = value ?? ''),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.label_outline),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 112,
                child: TextField(
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: const InputDecoration(
                    labelText: 'Tahun',
                    counterText: '',
                    prefixIcon: Icon(Icons.event_outlined),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () {
                          _searchController.clear();
                          _categoryController.clear();
                          _yearController.clear();
                          setState(() => _jenis = '');
                          _load(resetPage: true);
                        },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _load(resetPage: true),
                  icon: const Icon(Icons.filter_alt_outlined, size: 18),
                  label: const Text('Terapkan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArchiveCard(Map<String, dynamic> row) {
    final id = int.tryParse(_value(row, 'id')) ?? 0;
    final title = _value(row, 'perihal').isEmpty
        ? 'Dokumen tanpa perihal'
        : _value(row, 'perihal');
    final number = _value(row, 'no_surat');
    final date = _value(row, 'tanggal_surat');
    final type = _value(row, 'jenis');
    final category = _value(row, 'kategori');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: id > 0
            ? () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ArchiveDetail(id: id),
                  ),
                )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.blueLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 7),
                    if (number.isNotEmpty)
                      Text(
                        number,
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (type.isNotEmpty) _metaChip(type),
                        if (category.isNotEmpty) _metaChip(category),
                        if (date.isNotEmpty) _metaChip(date),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppColors.textGrey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaChip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textGrey,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String subtitle,
    String? action,
    VoidCallback? onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: AppColors.textGrey),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center),
          const SizedBox(height: 5),
          Text(subtitle,
              style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
              textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onPressed, child: Text(action)),
          ],
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _busy || _page <= 1
                ? null
                : () {
                    _page--;
                    _load();
                  },
            icon: const Icon(Icons.chevron_left),
            label: const Text('Sebelumnya'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '$_page / $_lastPage',
            style: const TextStyle(
                color: AppColors.textGrey, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _busy || _page >= _lastPage
                ? null
                : () {
                    _page++;
                    _load();
                  },
            icon: const Icon(Icons.chevron_right),
            label: const Text('Berikutnya'),
          ),
        ),
      ],
    );
  }
}

class ArchiveDetail extends StatelessWidget {
  final int id;

  const ArchiveDetail({super.key, required this.id});

  String _value(Map row, String key) => row[key]?.toString() ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Detail Arsip')),
      body: FutureBuilder<dynamic>(
        future: ApiClient.get(ApiConfig.arsipDetail(id)),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Arsip tidak dapat diakses.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final response = snapshot.data;
          if (response is! Map || response['data'] is! Map) {
            return const Center(child: Text('Data arsip tidak valid.'));
          }
          final row = Map<String, dynamic>.from(response['data'] as Map);
          final title = _value(row, 'perihal');
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.darkBlueBanner,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.archive_outlined,
                        color: Colors.white, size: 26),
                    const SizedBox(height: 12),
                    Text(
                      title.isEmpty ? 'Detail dokumen' : title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _value(row, 'no_surat'),
                      style: const TextStyle(color: Color(0xFFDCE8F8)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _detailCard('Informasi dokumen', row, const [
                ('no_surat', 'Nomor surat'),
                ('tanggal_surat', 'Tanggal surat'),
                ('jenis', 'Jenis dokumen'),
                ('kategori', 'Kategori'),
                ('tahun', 'Tahun'),
                ('keterangan', 'Keterangan'),
              ]),
              const SizedBox(height: 14),
              if (row['attachment_available'] == false)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Lampiran tidak tersedia untuk akun ini.'),
                  ),
                )
              else
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lampiran dokumen',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        AttachmentButton(
                          url: ApiConfig.arsipFile(id),
                          name: 'arsip-$id',
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _detailCard(
    String title,
    Map<String, dynamic> row,
    List<(String, String)> fields,
  ) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final field in fields)
              if (_value(row, field.$1).isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        field.$2,
                        style: const TextStyle(
                            color: AppColors.textGrey, fontSize: 11),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _value(row, field.$1),
                        style: const TextStyle(
                            color: AppColors.textDark, fontSize: 13),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
