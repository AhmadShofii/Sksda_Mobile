import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../models/surat_model.dart';
import '../services/surat_service.dart';
import 'preview_surat_page.dart';

class BuatSuratPage extends StatefulWidget {
  final VoidCallback onSuccess;
  final SuratItem? draft;

  const BuatSuratPage({super.key, required this.onSuccess, this.draft});

  @override
  State<BuatSuratPage> createState() => _BuatSuratPageState();
}

class _BuatSuratPageState extends State<BuatSuratPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomorController = TextEditingController();
  final _tanggalController = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final _penerimaController = TextEditingController();
  final _perihalController = TextEditingController();
  final _isiController = TextEditingController();

  bool _isLoading = false;
  int? _draftId;
  late String _agenda;
  PlatformFile? _pendingFile;
  bool _removeFile = false;

  @override
  void initState() {
    super.initState();
    final d = widget.draft;
    _draftId = d?.id;
    _agenda = d?.noAgenda ?? 'SK-${DateTime.now().microsecondsSinceEpoch}';
    if (d != null) {
      _nomorController.text = d.nomor;
      _tanggalController.text = d.tanggal;
      _penerimaController.text = d.pihak;
      _perihalController.text = d.perihal;
      _isiController.text = d.isi ?? '';
      if (d.filePath?.isNotEmpty == true) {
        _attachedFileName = 'Lampiran tersimpan';
        _attachedFileSize = '';
      }
    }
  }

  Future<void> _pickFile() async {
    if (_isLoading) return;
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'jpg', 'jpeg', 'png'], withData: true);
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.bytes == null || file.size == 0 || file.size > 10 * 1024 * 1024) {
        throw Exception('Lampiran tidak valid atau melebihi 10 MB.');
      }
      setState(() {
        _pendingFile = file;
        _removeFile = false;
        _attachedFileName = file.name;
        _attachedFileSize = '${file.size} byte';
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memilih lampiran.')));
    }
  }
  String? _attachedFileName;
  String? _attachedFileSize;

  @override
  void dispose() {
    _nomorController.dispose();
    _tanggalController.dispose();
    _penerimaController.dispose();
    _perihalController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  Future<void> _handleSave({bool isDraft = false, bool preview = false}) async {
    if (_isLoading) return;
    if (!isDraft && !_formKey.currentState!.validate()) return;
    if (!isDraft && (_nomorController.text.trim().isEmpty || _isiController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor dan isi surat wajib diisi.')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final saved = await SuratService.saveDraft({
        'no_agenda': _agenda,
        'no_surat': _nomorController.text.trim(),
        'tanggal': _tanggalController.text.trim(),
        'tujuan': _penerimaController.text.trim(),
        'perihal': _perihalController.text.trim(),
        'isi_surat': _isiController.text.trim(),
      }, id: _draftId);
      _draftId = saved.id;
      final file = _pendingFile;
      if (file != null) {
        await SuratService.uploadDraftFile(saved.id, file.name, file.bytes!);
        _pendingFile = null;
      } else if (_removeFile) {
        await SuratService.removeDraftFile(saved.id);
        _removeFile = false;
      }
      if (!mounted) return;
      widget.onSuccess();
      if (preview) {
        final detail = await SuratService.getDraft(saved.id);
        if (!mounted) return;
        final submitted = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => PreviewSuratPage(surat: detail)));
        if (!mounted) return;
        if (submitted == true) {
          widget.onSuccess();
          Navigator.pop(context);
        }
      } else {
        if (!isDraft) await SuratService.finalizeDraft(saved.id);
        if (!mounted) return;
        widget.onSuccess();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isDraft ? 'Draft tersimpan.' : 'Surat diajukan.')));
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Operasi belum terkonfirmasi. Periksa daftar draft/surat sebelum mengulang.')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openPreview() => _handleSave(isDraft: true, preview: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Buat Surat Keluar Baru',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // BREADCRUMBS & BADGE
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.arrow_back_ios,
                        size: 12,
                        color: AppColors.primaryBlue,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Surat',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  '  /  Buat Surat Keluar Baru',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'DRAFT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            const Text(
              'Buat Surat Keluar Baru',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Lengkapi form di bawah ini untuk membuat draft surat keluar baru.',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),

            // CARD 1: INFORMASI DASAR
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
                        Icons.access_time,
                        size: 18,
                        color: AppColors.primaryBlue,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Informasi Dasar',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // NOMOR SURAT
                  const Text(
                    'Nomor Surat *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nomorController,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Tinggalkan kosong untuk auto-generate',
                      hintStyle: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Format: B-[No]/K.XX/TU/[Bulan]/[Tahun]',
                    style: TextStyle(fontSize: 10, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 14),

                  // TANGGAL
                  const Text(
                    'Tanggal *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _tanggalController,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'YYYY-MM-DD',
                      hintStyle: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                      suffixIcon: const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: AppColors.textGrey,
                      ),
                      filled: true,
                      fillColor: AppColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Tanggal wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),

                  // PENERIMA
                  const Text(
                    'Penerima (Kepada Yth.) *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _penerimaController,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Kepala Balai Taman Nasional...',
                      hintStyle: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Penerima wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),

                  // PERIHAL
                  const Text(
                    'Perihal *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _perihalController,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Ringkasan isi surat...',
                      hintStyle: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Perihal wajib diisi'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // CARD 2: ISI SURAT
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
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        size: 18,
                        color: AppColors.primaryBlue,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Isi Surat',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Spacer(),
                      // Toolbar B, I, List
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.inputBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          children: [
                            Text(
                              'B',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 14),
                            Text(
                              'I',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 14),
                            Icon(
                              Icons.format_list_bulleted,
                              size: 15,
                              color: AppColors.textDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _isiController,
                    maxLines: 6,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Ketikkan isi surat di sini...',
                      hintStyle: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.inputBg,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // CARD 3: LAMPIRAN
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
                        Icons.attach_file,
                        size: 18,
                        color: AppColors.primaryBlue,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Lampiran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // DASHED UPLOAD ZONE
                  InkWell(onTap: _isLoading ? null : _pickFile, child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: AppColors.blueLight.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryBlue.withValues(alpha: 0.4),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Column(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.blueLight,
                          child: Icon(
                            Icons.cloud_upload_outlined,
                            color: AppColors.primaryBlue,
                            size: 22,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Klik untuk memilih file',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'PDF, DOCX, JPG (Max. 10MB)',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                  const SizedBox(height: 12),

                  // ATTACHED FILE CHIP
                  if (_attachedFileName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.inputBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.redLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf,
                              color: AppColors.red,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _attachedFileName!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  _attachedFileSize!,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 16,
                              color: AppColors.textGrey,
                            ),
                            onPressed: () {
                              setState(() {
                                _pendingFile = null;
                                _removeFile = _draftId != null;
                                _attachedFileName = null;
                                _attachedFileSize = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // BUTTON: AJUKAN SURAT
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isLoading
                    ? null
                    : () => _handleSave(isDraft: false),
                icon: const Icon(
                  Icons.send_outlined,
                  size: 16,
                  color: Colors.white,
                ),
                label: const Text(
                  'Ajukan Surat',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // BUTTON: PREVIEW
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isLoading ? null : _openPreview,
                icon: const Icon(
                  Icons.remove_red_eye_outlined,
                  size: 16,
                  color: AppColors.textDark,
                ),
                label: const Text(
                  'Preview',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // BUTTON: SIMPAN DRAFT
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _isLoading ? null : () => _handleSave(isDraft: true),
                icon: const Icon(
                  Icons.save_alt_outlined,
                  size: 16,
                  color: AppColors.textDark,
                ),
                label: const Text(
                  'Simpan Draft',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
