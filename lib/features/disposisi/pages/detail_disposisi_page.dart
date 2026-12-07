import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/disposisi_model.dart';
import '../services/disposisi_service.dart';

class DetailDisposisiPage extends StatefulWidget {
  final DisposisiItem item;

  const DetailDisposisiPage({super.key, required this.item});

  @override
  State<DetailDisposisiPage> createState() => _DetailDisposisiPageState();
}

class _DetailDisposisiPageState extends State<DetailDisposisiPage> {
  late DisposisiItem _item;
  final _catatanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _handleTerima() async {
    try {
      await DisposisiService.terimaDisposisi(_item.id);

      if (!mounted) return;

      final terbaru = await DisposisiService.getDisposisiDetail(_item.id);

      if (!mounted) return;

      setState(() {
        _item = terbaru ?? _item;
        if (terbaru == null) {
          _item.status = 'dalam_proses';
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Disposisi berhasil diterima.'),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menerima disposisi: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  Future<void> _handleTindakLanjut() async {
    final note = await _showInputDialog(
      'Isi Tindak Lanjut',
      'Tuliskan catatan tindak lanjut...',
    );

    if (!mounted || note == null) return;

    final catatan = note.trim();

    if (catatan.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan tindak lanjut wajib diisi.'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    try {
      await DisposisiService.isiTindakLanjut(_item.id, catatan);

      if (!mounted) return;

      final terbaru = await DisposisiService.getDisposisiDetail(_item.id);

      if (!mounted) return;

      setState(() {
        if (terbaru != null) {
          _item = terbaru;
        } else {
          _item.catatanTindakLanjut = catatan;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tindak lanjut berhasil disimpan.'),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan tindak lanjut: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  Future<void> _handleSelesai() async {
    try {
      // Ambil kondisi terbaru langsung dari backend.
      final terbaru = await DisposisiService.getDisposisiDetail(_item.id);

      if (!mounted) return;

      if (terbaru == null) {
        throw Exception('Detail disposisi tidak ditemukan.');
      }

      setState(() => _item = terbaru);

      if (_item.status == 'selesai') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Disposisi ini sudah selesai.')),
        );
        return;
      }

      final catatan = _item.catatanTindakLanjut?.trim() ?? '';

      if (catatan.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Isi dan simpan tindak lanjut terlebih dahulu.'),
            backgroundColor: AppColors.red,
          ),
        );
        return;
      }

      // Kirim penyelesaian hanya setelah validasi.
      await DisposisiService.selesaikanDisposisi(_item.id);

      if (!mounted) return;

      final hasil = await DisposisiService.getDisposisiDetail(_item.id);

      if (!mounted) return;

      setState(() {
        if (hasil != null) {
          _item = hasil;
        } else {
          _item.status = 'selesai';
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Disposisi berhasil diselesaikan.'),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyelesaikan disposisi: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  Future<String?> _showInputDialog(String title, String hint) async {
    String value = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        content: TextField(
          maxLines: 3,
          style: const TextStyle(fontSize: 12),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 11, color: AppColors.textGrey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: (v) => value = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
            ),
            onPressed: () => Navigator.pop(ctx, value),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _showTimeline() async {
    try {
      final rows = await DisposisiService.getTimeline(_item.id);
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (context) => AlertDialog(
        title: const Text('Riwayat disposisi'),
        content: SizedBox(width: 360, child: rows.isEmpty ? const Text('Belum ada riwayat.') : ListView(shrinkWrap: true, children: rows.map((row) => ListTile(
          title: Text('${row['aktivitas'] ?? ''}'),
          subtitle: Text([row['created_at'], row['user_name'], row['deskripsi'], row['catatan']].where((v) => v != null && v.toString().isNotEmpty).join('\n')),
        )).toList())),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Riwayat gagal dimuat.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        actions: [IconButton(tooltip: 'Riwayat disposisi', icon: const Icon(Icons.history), onPressed: _showTimeline)],
        titleSpacing: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Detail Disposisi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // MAIN CARD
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
                    Text(
                      _item.nomorDisposisi,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _item.sifat == 'SEGERA'
                            ? AppColors.redLight
                            : AppColors.orangeLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _item.sifat,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _item.sifat == 'SEGERA'
                              ? AppColors.red
                              : AppColors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Text(
                  _item.perihal,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const Divider(height: 24, color: AppColors.border),

                _infoRow('Nomor Surat Asal', _item.nomorSuratAsal),
                _infoRow('Asal Surat', _item.asalSurat),
                _infoRow('Pemberi Disposisi', _item.namaPengirim),
                _infoRow('Penerima Disposisi', _item.namaPenerima),
                _infoRow(
                  'Batas Waktu',
                  '${_item.batasWaktu}, ${_item.batasWaktuJam}',
                ),
                _infoRow('Status', _item.status.toUpperCase()),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // INSTRUKSI PIMPINAN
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
                      Icons.assignment_outlined,
                      size: 18,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Instruksi Pimpinan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '"${_item.instruksi}"',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textDark,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // TINDAK LANJUT & ACTIONS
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
                      Icons.task_alt_outlined,
                      size: 18,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Tindak Lanjut',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                if (_item.catatanTindakLanjut != null &&
                    _item.catatanTindakLanjut!.isNotEmpty) ...[
                  _infoRow('Catatan Staf', _item.catatanTindakLanjut!),
                  const SizedBox(height: 10),
                ],

                if (_item.status == 'menunggu')
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                      ),
                      onPressed: _handleTerima,
                      icon: const Icon(Icons.play_arrow, size: 16),
                      label: const Text(
                        'Terima & Mulai Kerjakan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                if (_item.status == 'dalam_proses') ...[
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                      ),
                      onPressed: _handleTindakLanjut,
                      icon: const Icon(Icons.edit_note, size: 16),
                      label: const Text(
                        'Isi Catatan Tindak Lanjut',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.green,
                      ),
                      onPressed: _handleSelesai,
                      icon: const Icon(Icons.check_circle_outline, size: 16),
                      label: const Text(
                        'Selesaikan Disposisi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],

                if (_item.status == 'selesai')
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.greenLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: AppColors.green,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Disposisi telah diselesaikan oleh staf.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
