import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../models/surat_model.dart';
import '../services/surat_service.dart';

class PreviewSuratPage extends StatefulWidget {
  final SuratItem surat;
  const PreviewSuratPage({super.key, required this.surat});
  @override
  State<PreviewSuratPage> createState() => _PreviewSuratPageState();
}

class _PreviewSuratPageState extends State<PreviewSuratPage> {
  SuratItem get surat => widget.surat;
  bool _busy = false;
  bool _uncertain = false;

  Future<void> _submit() async {
    if (_busy || _uncertain || surat.jenis != 'draft') return;
    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
        title: const Text('Ajukan surat?'),
        content: const Text('Draft akan diajukan melalui workflow resmi.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ajukan'))],
      ));
      if (!mounted || confirmed != true) return;
      await SuratService.finalizeDraft(surat.id);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _uncertain = true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengajuan belum terkonfirmasi. Kembali ke daftar dan periksa status sebelum mengulang.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await SuratService.downloadAttachment(surat);
      if (!mounted) return;
      final name = surat.filePath!.split(RegExp(r'[/\\]')).last;
      if (bytes.isEmpty || name.isEmpty) throw const FormatException('Lampiran kosong.');
      await FilePicker.platform.saveFile(dialogTitle: 'Simpan lampiran', fileName: name, bytes: bytes);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lampiran gagal disimpan.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: const Text('Detail / Preview Surat')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Text(surat.status, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4))]),
        child: DefaultTextStyle(style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Center(child: Text('PREVIEW SURAT', style: TextStyle(fontWeight: FontWeight.bold))),
            const Center(child: Text('Pratinjau data — bukan dokumen bertanda tangan')),
            const Divider(thickness: 2, color: Colors.black),
            Text('Nomor: ${surat.nomor}'),
            Text('Agenda: ${surat.noAgenda}'),
            Text('Sifat: ${surat.klasifikasi}'),
            Text('Tanggal: ${surat.tanggal}'),
            Text('Lampiran: ${surat.filePath?.isNotEmpty == true ? "Tersedia" : "Tidak tercatat"}'),
            Text('Hal: ${surat.perihal}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text('${surat.jenis == "masuk" ? "Pengirim" : "Tujuan"}: ${surat.pihak}'),
            const SizedBox(height: 16),
            SelectableText(surat.isi ?? '', style: const TextStyle(color: Colors.black87, fontSize: 13)),
            const SizedBox(height: 24),
          ]))),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Riwayat tercatat', style: TextStyle(fontWeight: FontWeight.bold)),
          if (surat.createdAt?.isNotEmpty == true) Text('Dibuat: ${surat.createdAt}'),
          if (surat.updatedAt?.isNotEmpty == true) Text('Diperbarui: ${surat.updatedAt}'),
          Text('Status saat ini: ${surat.status}'),
          const Text('Bukan riwayat audit lengkap.'),
        ]))),
      if (surat.filePath?.isNotEmpty == true) OutlinedButton.icon(onPressed: _busy ? null : _download, icon: const Icon(Icons.download), label: const Text('Simpan lampiran')),
      if (surat.jenis == 'draft') FilledButton(onPressed: _busy || _uncertain ? null : _submit, child: const Text('Ajukan Surat')),
      OutlinedButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('Kembali')),
    ]),
  );
}
