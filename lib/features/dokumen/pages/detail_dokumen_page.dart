import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/dokumen_model.dart';

class DetailDokumenPage extends StatelessWidget {
  final DokumenItem dokumen;

  const DetailDokumenPage({super.key, required this.dokumen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Dokumen'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Dokumen',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 32),
                  _info('Perihal', dokumen.judul),
                  _info('Nomor Surat', dokumen.kode),
                  _info('Tanggal', dokumen.tanggal),
                  _info('Klasifikasi', dokumen.kategori),
                  _info('Status', dokumen.status),
                  _info(
                    'Lampiran',
                    dokumen.filePath?.trim().isNotEmpty == true
                        ? 'Tersedia'
                        : 'Belum tersedia',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
